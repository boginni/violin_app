# CLAUDE.md

Rules for changing code in this repository. This repo started as a Flutter template (a
URL shortener showing every layer) and is becoming a violin practice app. Its
architecture is the same family as `music_transcriber` (`~/StudioProjects/music_transcriber`),
whose `CLAUDE.md` is the reference for the rules below. **Where the current code and
these rules disagree, the rules describe the target. Don't fix that gap on the side of
another task:** point it out and let the user decide (see "Refactor map").

`docs/` (ARCHITECTURE, CONVENTIONS, TESTING, PACKAGES) and the skills in `.claude/skills/`
describe the original template. They are still right about the layers, the `Result`
contract and the routing. **Where they conflict with this file, this file wins.** Known
conflicts are listed under "Stale template docs".

## Project

Violin App listens to the microphone and shows what is being played: pitch, pitch class,
the nearest open string, and a live spectrum drawn with fragment shaders.
- **Capture:** `record`, as PCM16 streams.
- **Detection:** autocorrelation (`PitchDetector`) and mapping to pitch classes
  (`PitchClassFormat`) live in `../music_lib/packages/pitch_detection`, shared with the
  other music apps: change them there, following music_lib's `CLAUDE.md`. The nearest
  open string within 35 cents (`ViolinOpenStringLocator`) stays here.
- **Drawing:** shaders in `packages/violin_shaders`.
- **Platforms:** Windows and Linux (`windows/`, `linux/`). On Linux, `record` captures
  through `parecord`, so the machine needs PulseAudio or PipeWire's `pulseaudio-utils`.

Domain vocabulary is **English**, with music and violin terms (`pitch`, `pitch class`,
`cents`, `open string`, `spectrum`, `capture`, `detection`).

## Commands

```bash
flutter pub get
cd packages/violin_l10n && flutter gen-l10n   # needed before analyze: the generated file isn't committed
dart analyze                    # after gen-l10n; also runs architecture_lints
flutter test                    # there is no test/ folder yet; only packages/violin_design_system has tests
flutter run
```

`.puro.json` pins the Flutter environment (`stable`) for the puro version manager. If
`flutter` resolves to another SDK, use `puro flutter …`.

Verify every change with `dart analyze` (`flutter analyze` leaves out `architecture_lints`) and the tests; say when a change isn't
exercised by tests.

## Real-time audio comes first

A tuner-like view is judged by latency and steadiness. These rules outrank the
architecture rules where they conflict:
- **The capture → analysis → frame path never goes through the UI layer.** Today the
  controller receives every microphone chunk and feeds it back to
  `AudioProcessingRepository.feed`. The target is a repository that composes capture and
  analysis, so the controller only watches results.
- **Per-chunk work stays cheap:** no `Result` wrapping, logging or allocation-heavy
  work per audio chunk. Failures surface once, at start and stop.
- **Measure before keeping.** A change to detection (thresholds, window size, the
  autocorrelation) is checked against recordings with known notes: each open string,
  a scale, a held note with vibrato. Not by ear alone, and not only by unit tests.
- **Keep the three questions separate:** what is being played (the detected pitch), how
  it's named (pitch class, the open string) and how it's drawn (spectrum, shaders).

## Architecture

```
lib/main.dart          bootstrap only
lib/src/domain/        entities, params, repository interfaces. Pure Dart: no Flutter, no dio.
lib/src/external/      datasources, wrappers, repository impls, models, interceptors
lib/src/ui/            app/ (composition root, routes), one folder per feature
packages/              workspace packages, each exportable as is
test/src/              mirrors lib/src/
```

### Layer rules (non-negotiable)

- `ui` imports only `domain` and workspace packages, never `external/`. Sole exception:
  `ui/app/app_dependencies.dart` (composition root).
- `domain` never imports `external/`, `ui/`, Flutter or `dio`.
- `external` implements domain contracts and is the only layer touching SDKs and I/O
  (`record`, `dio`, shader loading, files). Static or singleton SDK calls go behind a
  class (`MicrophoneChannel`).
- Platform checks and `dart:io` types never leak into `domain` or `ui`.
- Constructor parameters are interface types, never `*Impl`.

### Repository chain

```
domain/repositories/x_repository.dart          abstract interface class XRepository { Future<Result<T>> ... }
external/datasources/x_datasource.dart         class XDatasource { Future<T> ... }   // throws
external/repositories/x_repository_impl.dart   try { return Result.success(await datasource.m()); } catch (e, s) { return Result.failureFromCatch(e, s); }
```
- **Datasources are the backend:** all I/O happens there and nowhere else.
- **Repositories own business logic and composition.** They may combine several
  datasources and the pure DSP classes (detector, mapper, locator, sample buffer) into
  one object.
- **The DSP classes are pure computation**, constructor-injected and unit-tested on
  their own. They live in `external/services/` today. Moving them (for example to
  `external/audio/`) is a rename to propose, not to do on the side.
- **Streams:** the repository owns the subscription and exposes `watch(onResult)` and
  `stopWatching()`, as music_transcriber's `ServerRepositoryImpl.watchStatus` does.
  Controllers and stores hold no subscriptions.
- New failures extend `Failure` and set `isFatal`: domain ones in `domain/`, I/O ones in
  `external/architecture/`.

### UI feature

Layout per feature: `ui/<feature>/<feature>_routes.dart`, `controllers/`, `pages/`,
`components/` (reference: `ui/spectrum`, minus the issues listed under "Refactor map").
- `XStore extends ChangeNotifier implements ValueListenable<XStoreState>`, with a
  **sealed** `XStoreState` and a factory constructor per state (`SpectrumStore`).
  Only the store calls `notifyListeners()`.
- **A state is a screen, not a variant** (the Cubit pattern, without the package).
  Each state is one distinct thing the page shows, paired with its own component:
  `initial`, `loading`, `empty`, `success`, `failure`, plus a domain state only when
  the page truly looks different (`SpectrumStore` has `idle(program)` and
  `listening(program, spectrum)`). Data lives only in the state where it exists
  (the `FragmentProgram` only in `idle`/`listening`), so nothing is `late` or
  nullable waiting for a load. Never split one screen into several states that
  build the same component with small changes (`permissionFailure` next to
  `failure`, `listeningWithNote`, `successSaving`): that difference is data inside
  the state (the `Failure` type, a flag, a mode enum) or a nested store. Two states
  that build the same component are one state.
- **A store with states always starts in `initial`**
  (`XStoreState _state = XStoreState.initial();`), the page before the controller
  has acted: an empty form, or a blank frame on a page that loads on open. Only the
  controller moves it on (`init()` → `loading` → `success` / `empty` / `failure`).
- **Plain fields sit next to the states** (MobX-style fields with
  `notifyListeners`, without the package) for what exists whatever the state is:
  the selected tab, a filter, form controllers (`AppStore.themeMode`). A value that
  only exists once loaded goes in its state instead. A page with a single screen
  has fields only, no sealed state (the splash spinner, the shell): don't invent
  `initial` / `success` just to have a pair; add the sealed state when a second
  screen appears.
- **Constructors run no logic**, in any class (stores, controllers, routes,
  repositories, datasources, wrappers, DSP classes, widgets): they only assign
  fields and create the objects the class owns in field initializers (a store's
  `TextEditingController`, `AudioSampleStore`'s `StreamController`). No loading,
  I/O, subscriptions, listeners, `init()` calls, computation or branching; that
  starts in an explicit method (`controller.init()`, called by the page after the
  first frame; `startAudioProcessing()`).
- **The store holds all state** that affects what the user sees or submits: data
  (the latest spectrum, the loaded `FragmentProgram`), form values, filters, toggles,
  and any controller (`TextEditingController`, `ScrollController`,
  `AnimationController`, `FocusNode`…) needed to restore the widget as the user left
  it. The store creates those controllers and disposes them in its `dispose()`;
  pages and components keep no variables of their own. Judge by effect, not by type:
  "it's a controller" doesn't make it plumbing.
- **A small widget may keep a controller that only animates what the store already
  says.** `AnimatedShaderWidget` may own the `Ticker` that advances shader time, and a stop
  button's expand `AnimationController` can live in the button, as long as
  `isListening` or `isExpanded` is in the store.
- **Per-item state goes in nested stores.** A page store (or its success state) holds
  a list of item stores, for example one `OpenStringStore` per open string, each with
  its own `isExpanded`, and its controller too when that matters.
- When unsure whether something is state or plumbing, ask.
- **Stores hold only state and the UI controllers above:** no subscriptions, timers
  or I/O handles. (Today `SpectrumStore.subscription` breaks this.)
- **Controllers are `const`, stateless plain classes:** only `final` injected
  dependencies (repositories positional, stores as `required` named, child
  controllers). No mutable fields, `late`, caches, timers or subscriptions. They set
  `store.state` and nothing else UI-related.
- **On failure:** `store.state = XStoreState.failure(result.failure); result.failure.throwError();`.
  Whether non-fatal failures are also thrown is a decision to confirm.
- **Pages:** `XPage` is a `StatefulWidget` that calls `controller.init()` in a post-frame
  callback, then switches exhaustively over the state (`ListenableBuilder`, never
  `if/else` chains): one component per state, one state per component.
- **Naming:** `XComponent` is a page section that takes primitives, callbacks and the
  store-owned controllers it binds to.
  `XWidget` is a small reusable piece. Role suffixes `_dialog`, `_tile`, `_modal` and
  `_builder` stay.

### Routing

Every screen must open from its URL alone.
- Inputs are primitives in path and query params, never objects passed through `extra`,
  constructors or globals.
- `getRouteFromParams` rebuilds the route from params, parsed leniently. Every screen
  copes with missing or invalid params.
- Each feature has an `XRouteConfig extends AppRouteConfig` and an `XRoute extends AppRoute`,
  registered in `ui/app/app_routes.dart`. The route builds the stores and controllers.
- Navigate with typed routes (`context.goToRoute(XRoute(...))`), never raw paths.

### Dependency injection

- Register datasources and repositories in `AppDependencies._registerAll`: `registerFactory<Interface>(() => Impl(i.get(), ...))`. Never register
  controllers or stores (except the app-wide `AppStore`); routes build those.
- Something process-wide (the recorder, the detection config) is a singleton with a
  one-line `///` saying why.
- **Only routes use the service locator.** Locator-resolved dependencies are positional
  and typed by interface. Everything the caller builds is `required` named.
- Configuration is compile time only, through `EnvironmentSettings` (`String/bool.fromEnvironment`)
  fed by `--dart-define-from-file=.env`. New keys go in `.env` and `example.env`.

### Workspace packages (`packages/`)

| Package | Holds | Depends on |
| --- | --- | --- |
| `violin_l10n` | Strings (`.arb`) and `context.l10n` | — |
| `violin_assets` | Images, fonts and other assets | — |
| `violin_design_system` | Design-system widgets | `violin_assets` |
| `violin_shaders` | Fragment shaders and their generated path constants | — |

`error_handler_with_result` (`Result<T>`, the `Failure` hierarchy) and `custom_go_router`
(typed routes over `go_router`) come from `../feature_support_lib/packages/`, by path,
shared with other projects. Don't change them from here: that repository has its own
`CLAUDE.md`.

- A package never imports the app or another package's `lib/src`. Edges go only along
  the table.
- Each package is complete: its own `pubspec.yaml` (`resolution: workspace`),
  `README.md`, `CHANGELOG.md` and barrel file. Most packages still lack a `CHANGELOG.md`;
  add one when touching them.
- `violin_shaders/lib/src/violin_shaders_shaders.g.dart` is generated by
  `packages/violin_shaders/scripts/generate_sources.dart`. Re-run the script after
  adding a shader; never edit the file by hand.
- **Strings:** UI text goes in both `intl_en.arb` and `intl_pt.arb` and is used through
  `context.l10n.<key>`.
  - Name each key after its English text, in snake_case: "Start listening" →
    `start_listening`.
  - Use `x`, `y`, `z`, `w` for variables.
  - Prefixed keys (`spectrum_start_listening`, `app_title`) and `{count}` placeholders
    are legacy: never copy them.
  - The agent may move hard-coded UI strings in its own diff into both files and run
    `flutter gen-l10n` without asking.
- Don't extract new packages unasked; suggest it when it clearly fits.

### Tests

- Mirror `lib/` under `test/src/`. Name tests `given ... when ... then ...`.
- Start with the pure DSP classes: the detector, mapper and locator, against
  synthesized sine waves and recorded notes with known pitches.
- Widget tests inject fake repositories and stores. No real microphone.
- Visual checks may render scratch goldens outside the repo; don't commit new goldens
  unasked.

## Code style

- Follow `analysis_options.yaml` (relative imports, single quotes, trailing commas).
- **No comments**, except `// BUG:`, `// TODO:` and `// REFACTOR:`, and `///` before a declaration for something truly
  non-obvious (a measured threshold, a platform quirk, a workaround).
- `dart analyze` also runs `architecture_lints` (`../feature_support_lib`, its README lists every rule): new code follows them.
- Enum types end with `Enum` and live in a file named after them: `PitchClassEnum` in
  `pitch_class_enum.dart`. Generated code is exempt.
- Small single-purpose classes; split rather than grow. Prefer `const` constructors and
  immutable state.
- No `bloc`, `provider`, `riverpod`, `freezed` or `json_serializable`. State is
  hand-rolled with `ChangeNotifier`, and JSON is hand-written on `*Model` classes.

## Coupling and duplication

- **Duplicate rather than tie together.** Extract only with a real purpose: a
  meaningful named operation, hidden complexity, or a true single point of change.
- No features reaching into each other's controllers, stores or components.
- **Share what must have one source of truth** (domain contracts, `Result`/`Failure`,
  routing, design system) through a domain contract or a package.

## Refactor map (current → target)

1. **Remove the template's example feature** once nothing depends on it: `ui/home`
   (the URL shortener), `ShortenUrl*`, `shorten_url_history_provider`, and its l10n keys.
2. **Spectrum:**
   - capture and analysis are composed in one repository, which owns both
     subscriptions;
   - `SpectrumStore` loses `subscription`;
   - the `Future.delayed(1 s)` in `SpectrumController.init` goes.
3. **Tests:** create `test/src/`, starting with the DSP classes.
4. **l10n keys** move to literal names.
5. **Warnings:** the 2 in `spectrum_listening_component.dart`.
6. **State in stores** (`docs/harness/pending-fixes.md`, 0001): form validation and
   input reading move out of `HomePage`; `HomeStore` disposes its `urlController`.
7. **Store states** (`docs/harness/pending-fixes.md`, 0002): `HomeStore`'s
   states build the same `HomeHeaderComponent`. Closed by
   item 1 if the home feature goes first.

## Stale template docs

These parts of `docs/`, `README.md` and the skills no longer match the repo:
- **The README and docs call this "a Flutter template"** with a URL shortener as the
  example. The canonical feature is now `spectrum`.
- **`test/` doesn't exist.** The docs and the `new-feature` skill describe a mirrored
  test tree, golden files and a `test/src/domain/repositoires/` folder that aren't
  there.
- **The "three tests per repository" rule** (interface contract test, impl test,
  datasource test). music_transcriber only asks for tests that exercise behaviour;
  keep or drop the contract tests deliberately.
- **`--dart-define` only, with `example.env` as unused placeholders.** The target is
  `--dart-define-from-file=.env` with real keys.

Update them when the refactor makes them more wrong, or replace them with this file;
ask first.

## Decisions to confirm

- **Non-fatal failures:** today they're shown but not thrown (`if (failure.isFatal)
  failure.throwError()`). music_transcriber throws every failure for the global
  handler. Pick one.
- **Package prefix:** `violin_*` here and `app_*` in music_transcriber. Shared packages
  would need one name.

## Don't touch without asking

- `.env`, `.puro.json`, the version in `pubspec.yaml`.
- The `windows/` and `linux/` runners.
- Microphone recordings used as test fixtures: they stay out of git unless the user
  made them and says so.

## Git

- Commit only when the current request asks for it.

## Sibling projects

This is one of several music apps the user is building: `music_transcriber`
(recording → sheet music, with a SoundFont player), `vaibe_piano` (MIDI keyboard →
SoundFont piano) and this violin app. They keep validating the same pieces:
- real-time audio in and out;
- pitch and note naming (letters and do re mi, cents);
- spectra;
- the same architecture and workspace packages.

When one of these pieces is changed here, keep it easy to lift into a
shared package later: no app imports inside it, and a constructor-injected interface.
Don't create the shared package unasked; point out when one would fit.
