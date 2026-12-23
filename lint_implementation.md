# architecture_lints: new rules in violin_app

I turned on all 14 rules that `analysis_options.yaml` didn't list yet:
`avoid_dart_io`, `repository_takes_no_functions`, `data_store_holds_state`,
`factory_without_io`, `repository_methods_return_future`, `max_two_plain_checks`,
`avoid_negated_if`, `avoid_nested_ternary`, `plain_collection_elements`,
`avoid_map_entry_pattern`, `blank_line_around_collection_for`, `doc_comment_shape`,
`avoid_if_wrapping_if`, `assets_in_assets_package`.

At first they reported 17 findings. 15 are fixed. The 2 left are in generated files (see
below). The 18 findings from the older rules were there before this change and I left them
alone. `dart analyze` shows 0 errors and 0 warnings. The `violin_design_system` tests
pass. Nothing in the app has tests (`test/` doesn't exist), so none of the app changes
below are covered by a test.

## What changed

| Rule | Where | Fix |
| --- | --- | --- |
| `repository_methods_return_future` | `MicrophoneRepository.getCurrentStream` | now returns `Future<Result<Stream?>>`. Nothing outside the impl calls it. |
| `avoid_negated_if` | `MicrophoneDatasource.startStream` | `if (hasPermission == false)` |
| `avoid_negated_if` + `max_two_plain_checks` | `SpectrumController._onSpectrum` | `final isListening = state is SpectrumStoreSuccessState && state.isListening;` then `if (result.isSuccess && isListening) {…}`. Dart still promotes `state` through the local, as the README says. |
| `avoid_nested_ternary` | `SpectrumController.stop`, `NoteDetailsComponent`, `InverseBrightnessBuilder` | the inner ternary moved into a named local (`processingFailure`, `offTuneText`, `oppositeTheme`) |
| `data_store_holds_state` | `DetectionConfigStore` | `get()`/`set()` became one public field, `config`. The repository and datasource read and write it. |
| `data_store_holds_state` | `ShortenUrlHistoryStore` | its async `getHistory`/`save`/`remove` moved into `ShortenUrlDatasource`, which was their only caller (`remove` was never used). The template feature is going away anyway (Refactor map item 1). |
| `doc_comment_shape` | `AudioSampleStore`, `SpectrumStoreSuccessState.spectrum`, `AnimatedColorsPainter` | rewritten in Flutter's doc style with a `[reference]` |
| `doc_comment_shape` | `SpectrumListeningComponent` | that one was a `/// TODO:`, so it became a `// TODO:` comment |

## Left as they were

- **`doc_comment_shape` on the generated barrels** (`violin_assets.dart`,
  `violin_shaders.dart`). Both `generate_sources.dart` scripts write
  `/// GENERATED CODE - DO NOT MODIFY BY HAND`, a library-level doc comment. Changing
  the script to write `//` would trade this finding for an `avoid_comments` one. My
  suggestion: the lints should skip files that start with a `GENERATED CODE` header, or
  `doc_comment_shape` should treat that line as a tag.

## Possible lint bugs and conflicts

1. **`name_what_it_is` reports a setter's `value`.** The README says an empty noun is
   "fine as a setter's value". Even so, `set themeMode(ThemeMode? value)`
   (`app_store.dart:18`, `:23`), `set state(SpectrumStoreState value)`
   (`spectrum_store.dart:16`) and `home_store.dart:15` are all reported. This looks like
   a bug in the exemption.
2. **`name_what_it_is` on parameter names Flutter chooses.** It reports
   `ValueListenableBuilder`'s `(context, value, child)` and `NestedScrollView`'s
   `innerBoxIsScrolled` (`home_page.dart:117`). Renaming them works, but the names come
   from the framework's callback signature, so an exemption might fit.
3. **`repository_takes_no_functions` disagrees with this repo's `CLAUDE.md`.**
   The lint says the repository hands back a `Stream` and the caller's store keeps the
   subscription. `CLAUDE.md` says the opposite: the repository owns the subscription and
   exposes `watch(onResult)`/`stopWatching()`, and "controllers and stores hold no
   subscriptions" (the music_transcriber pattern). Nothing is reported today, but Refactor
   map item 2 (one repository that composes capture and analysis) would hit this
   directly. **One of the two needs to change before that refactor.**
4. **`class_says_what` and the DSP classes** (this was already reported before this
   change). `ViolinOpenStringLocator` and `MicrophoneCaptureTransformer` are reported
   because `Locator` and `Transformer` aren't on the suffix list. `CLAUDE.md` calls them
   pure DSP classes. Renaming them, for example to `…Format`, would read worse. Adding
   `Locator`/`Transformer` (or a `Detector` family) to `class_suffixes.dart` might be
   better.
5. **`avoid_negated_if` → `hasPermission == false`.** This satisfies the rule, but it
   reads worse than `!hasPermission`. The real fix would be for
   `MicrophoneChannel.hasPermission()` to have a positively named counterpart. I didn't
   change the wrapper's API.
6. **`data_store_holds_state` makes stores public bags of mutable fields.**
   `DetectionConfigStore.config` can now be written by anyone who holds the store. That
   is what the rule asks for, but it's worth knowing that it is a trade-off.

## Not done

- No commit: this request didn't ask for one.
- The 18 findings from older rules (mostly `name_what_it_is` `value`, see item 1) weren't
  part of this task.
