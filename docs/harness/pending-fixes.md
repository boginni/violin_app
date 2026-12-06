# Pending fixes

Code that doesn't yet follow a harness rule. Each section names the rule's
proposal, the affected files, what to change and the suggested refactor. Remove an
entry once the code follows the rule.

## 0001-state-and-widget-variables

**Rule** (`CLAUDE.md` → UI feature): the store holds everything needed to restore a
widget as the user left it, values and controllers alike (`TextEditingController`,
`ScrollController`, `AnimationController`, `FocusNode`…), and creates and disposes
those controllers. Pages and components keep no variables of their own. A small
widget may own a controller that only animates what the store already says.
Per-item state goes in nested stores. When unsure, ask.

### 1. `HomePage` validates and reads input itself

- **Files:** `lib/src/ui/home/pages/home_page.dart`,
  `lib/src/ui/home/controllers/home_controller.dart`,
  `lib/src/ui/home/controllers/home_store.dart`,
  `lib/src/ui/home/components/home_header_component.dart`.
- **What's wrong:** the `urlController` already lives in `HomeStore`, but the page
  does the work around it: `onShortenUrl` calls `store.formKey.currentState.validate()`
  and reads `store.urlController.text`; `urlValidator` is page logic; on failure the
  page resets `store.state` and re-submits in a post-frame callback; `onTapEntity`
  calls `controller.runtimeRepository` directly. Validation and input reading can't
  be tested through the controller and store.
- **Suggested refactor:**
  - `HomeController.shortenUrl()` takes no argument: it reads
    `store.urlController.text`, validates it, and on an empty URL sets a store state
    (for example `HomeStoreState.invalidUrl()`) instead of returning a string from a
    page validator. The page maps that state to `context.l10n.url_cannot_be_empty`.
  - Drop `formKey`/`Form` once validation is in the controller (the `GlobalKey` only
    exists to let the page validate).
  - Move `onTapEntity`'s copy into `HomeController.copyUrl(entity)`, which sets a
    store value the page shows as the snackbar.
  - Retry after failure becomes a controller call, not page-side state writes.
- **Note:** refactor-map item 1 removes the whole `home` feature. If that happens
  first, this entry is closed by deletion; don't refactor code that is about to go.

### 2. `HomeStore` never disposes its `urlController`

- **Files:** `lib/src/ui/home/controllers/home_store.dart`,
  `lib/src/ui/shell/shell_routes.dart` (builds `HomeStore` as `late final`).
- **What to change:** add `@override void dispose() { urlController.dispose(); super.dispose(); }`
  to `HomeStore`, and make sure something calls `store.dispose()` when the screen
  goes away (the page's `dispose()` is the usual place, since routes keep the stores
  in `late final` fields and have no teardown hook). Same note as item 1.

### 3. `SpectrumStore` holds a subscription (related)

- **File:** `lib/src/ui/spectrum/controllers/spectrum_store.dart`
  (`StreamSubscription<MicrophoneCaptureEntity>? subscription`), cancelled from
  `SpectrumController.dispose()`.
- **What to change:** already on the refactor map (item 2). The new rule lets stores
  hold UI controllers, not subscriptions: the subscription moves into the repository
  that composes capture and analysis (`watch(onResult)` / `stopWatching()`).

### Checked and compliant

- `ui/app/widgets/shader_builder.dart`: owns a `Ticker` and `elapsedTime` that only
  advance shader time; allowed by the small-widget exception. (Unrelated to this
  rule: it disposes the ticker in `deactivate()` instead of `dispose()`.)
- `ui/app/widgets/ticker_builder.dart`: same exception. (Unrelated: the ticker is
  never disposed and `elapsedTime` changes without `setState`.)
- `ui/spectrum/pages/spectrum_page.dart`, `ui/splash/splash_page.dart`,
  `ui/shell/shell_page.dart`: no variables of their own.
- `ui/app/app_widget.dart`: `final theme = const MaterialTheme()` is a constant, not
  state.
- The loaded `FragmentProgram` already lives in the store
  (`SpectrumStoreIdleState.program`, `SpectrumStoreListeningState.program`).

## 0002-store-states-and-constructors

**Rule** (`CLAUDE.md` → UI feature): a state is a screen, not a variant: one
component per state, one state per component, and data only in the state where it
exists. A store with states starts in `initial`; only the controller moves it on.
Values that exist in every state are plain fields; a single-screen page has fields
only, no sealed state. Constructors only assign fields and create owned objects.

Done in this pass: `SpectrumStore` merged its two sealed types (`pageState` and
`state`) into one `SpectrumStoreState` (`initial`, `loading`, `failure`,
`idle(program)`, `listening(program, spectrum)`), starting in `initial`;
`failure`/`permissionFailure` (same component) became one `failure`, the message
chosen from `failure is PermissionFailure`; the listening-time failure that threw
`UnimplementedError` now shows the failure screen; `SpectrumPage` calls
`controller.init()` (was `loadPage`) after the first frame. `SplashStore` and
`ShellStore` (single screen, states nobody switched on) were removed;
`SplashController.init()` replaces the page's call into `appController`.

### 1. `HomeStore` starts in `success` and has three states for one screen

- **Files:** `lib/src/ui/home/controllers/home_store.dart`,
  `lib/src/ui/home/controllers/home_controller.dart`,
  `lib/src/ui/home/pages/home_page.dart`.
- **What's wrong:** `HomeStoreState` starts in `success` (meaning "form ready"), and
  `loading`, `failure` and `success` all build `HomeHeaderComponent` with a flag or
  an error text. By the rule they are one screen.
- **Suggested refactor:** the header is a single screen, so `HomeStore` drops its
  sealed state for plain fields (`isLoading`, `Failure? failure`) next to
  `urlController`; the page builds one `HomeHeaderComponent` from them.
  `ShortenHistoryStore` already follows the rule.
- **Note:** refactor-map item 1 removes the `home` feature; if that happens first
  this entry closes by deletion. Left undone for that reason, like 0001.

### 2. `SpectrumStoreListeningState.spectrum` is nullable

- **File:** `lib/src/ui/spectrum/controllers/spectrum_store.dart`.
- **Why it's left:** it is null between `start()` and the first full analysis
  window. That's a moment of the listening screen (the microphone is open, the stop
  button applies), not a different screen, so it stays data inside `listening`.
  Confirm with the user; the alternative is a `starting(program)` state with its
  own component.

### 3. `SpectrumController` is not `const` and holds `_spectrumSubscription`

- Already refactor-map item 2 and 0001 item 3; untouched here. Its constructor runs
  no logic, so it doesn't break this rule.

### Checked and compliant

- Constructors in `external/` (datasources, repositories, `RecorderWrapper`, DSP
  classes, `AudioSampleBuffer`), routes (`late final` fields only), `AppRoutes`,
  `AppStore`, `ShortenHistoryStore` (starts in `initial`, one component per state).
- `AppStore`: plain fields only (`themeMode`, `locale`), no sealed state.
