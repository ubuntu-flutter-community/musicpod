# Flutter Project: MusicPod

MusicPod is a cross-platform music, radio, and podcast player built with Flutter, Riverpod (`@riverpod`), `get_it` + `injectable`, Drift, `go_router`, `media_kit`, and `yaru`.

- **Flutter SDK**: Always use `fvm` (`fvm flutter ...`, `fvm dart ...`). The pinned Flutter version is defined in `.fvmrc`.
- **Primary targets**: Desktop (Linux/Snap, Windows, macOS) is the primary truth; keep `android/` intact without duplicating app shells.

---

## Flutter Architecture & Design System Rules

### 1. Zero Hardcoded Dimensions, Padding, Radius, Colors, Routes & UI Structure
- **Spacing & Padding**: NEVER hardcode raw numbers like `EdgeInsets.all(16)` or `SizedBox(height: 12)` in new or refactored code.
  Always use the `A.*` design tokens from `lib/common/theme/app_dimens.dart` (add missing tokens to `app_dimens.dart` first):
  - Spacings: `A.tinySpacing` (4), `A.smallestSpacing` (5), `A.smallSpacing` (8), `A.mediumSpacing` (10), `A.compactSpacing` (12), `A.mediumPlusSpacing` (15), `A.defaultSpacing` (16), `A.largeSpacing` (20), `A.bigSpacing` (24), `A.extraBigSpacing` (32).
- **Border Radius**: NEVER hardcode raw radii like `BorderRadius.circular(12)` or import `package:yaru/yaru.dart` just for `kYaru*` constants.
  Always use tokens from `lib/common/theme/app_dimens.dart`:
  - `A.inputDecorationRadius` (6), `A.buttonRadius` (8), `A.menuRadius` (8), `A.themeContainerRadius` (10), `A.containerRadius` (12).
- **Colors**: NEVER hardcode raw colors (e.g. `Colors.blue` or `Color(0xFF...)`) in widgets.
  Always use theme defaults, `AppColors` (`lib/common/theme/app_colors.dart`), `context.colorScheme.<color>`, `lib/extensions/color_scheme_x.dart`, and `lib/extensions/color_x.dart` (`scale`, `contrastColor`, etc.).
- **Icon Sizes**: Rely on theme defaults where unchanged, or use `A.tinyButtonIconSize` (13), `A.iconSize` (20), `A.mobileIconSize` (24).
- **Theme Detection (Yaru vs. Phoenix)**:
  - NEVER watch `settingsBoolManagerProvider(SPKeys.useYaruTheme)` in feature or common UI widgets.
  - Always read `context.isYaruTheme` / `theme.isYaru` (backed by `AppThemeStyle` `ThemeExtension` in `lib/common/theme/app_theme.dart`). Only the root app shell (`lib/app/view/musicpod.dart`) and theme settings (`lib/settings/view/theme_section.dart`) may read `SPKeys.useYaruTheme`.
- **Minimizing `yaru` Coupling**:
  - Do NOT import `package:yaru/yaru.dart` for extensions (`ColorX`, `ColorSchemeX`, `contrastColor`) or layout constants (`kYaru*`); use MusicPod's local extensions and `A.*`.
  - When a file still needs genuine Yaru widgets (`YaruSelectableContainer`, `YaruDialogTitleBar`, etc.) alongside local color extensions, hide `YaruColorExtension, YaruColorSchemeExtension` from the `yaru` import.
- **Routes**: Always reference route constants from `PageIDs` (`lib/app/page_ids.dart`) and `lib/app/app_router.dart` instead of hardcoded path strings.
- **Widgets & Granularity**:
  - Prefer explicit inline function types (`void Function(T)`) over typedef aliases like `ValueChanged<T>` for widget callbacks.
  - Keep `build()` methods as small as possible. Always extract subtrees into dedicated `Widget` classes in their own files — **NEVER** write `_buildXxx()` helper methods.
  - **Input Decoration**: Rely on `ThemeData.inputDecorationTheme` (configured via `createInputDecorationTheme` in `lib/common/theme/app_theme.dart` and `lib/common/theme/yaru_theme_tweaks.dart`) with standard `InputDecoration(...)` instead of branching on Yaru vs. Material.
  - **Horizontal Scrolling**: Wrap horizontally scrollable rows/grids in `ScrollableHorizontalBar` (`lib/common/view/scrollable_horizontal_bar.dart`; use `scrollViewBuilder` for lazy `ListView`/`GridView`). Keep `showButtons: false` (default, edge-fade only) on multi-bar screens; enable `showButtons: true` only on standalone bars.
  - **Dropdown Chips**: Use `MenuAnchor` + `FilterChip` (avoid `PopupMenuButton` wrapping `IgnorePointer(child: FilterChip)`) for native rounded splashes without hover jitter.
  - **No Emoji Country Flags**: Do not render Unicode flag emojis (unsupported on Windows); display localized country names instead.

### 2. Localization (i18n / l10n)
- **Zero Hardcoded User-Facing Strings**: NEVER put raw user-facing strings into UI widgets.
- Add new strings to `lib/l10n/app_en.arb` (other locales are managed via Weblate).
- Run `fvm flutter gen-l10n` after modifying ARB files.
- Access strings in widgets exclusively via `context.l10n.<key>`.

### 3. Dependency Injection, Services & Riverpod State Management
- **App Bootstrap**:
  - `ProviderScope` lives at the top in `lib/main.dart`.
  - `MusicPod` (`lib/app/view/musicpod.dart`) owns the single `MaterialApp.router` (`MusicPodMaterialApp`), runs `configureDependencies()`, and renders `SplashScreen` / `ErrorBody` (with retry) inside `MaterialApp.router`'s `builder:`.
  - Never read DI-backed Riverpod providers before `configureDependencies()` completes.
- **Services (`injectable` + `get_it`)**:
  - Register services via `injectable` + `get_it` (`di<...>()` from `lib/dependencies.dart`).
  - Prefer keeping UI widgets decoupled from `di<...>()` — route service operations and state through Riverpod managers.
  - In Riverpod managers, inject services cleanly without defensive nullable workarounds (`isRegistered<X>() ? di<X>() : null`).
- **Minimal State & Minimal Managers**:
  - Keep every state class and Riverpod manager as small and single-purpose as possible.
  - Always use **class-based, code-generated** providers (`@riverpod`). Only use `@Riverpod(keepAlive: true)` when genuinely required.
  - NEVER fake synchronous managers for async work via `Future.microtask` — use an async (`Future`-returning) notifier instead.
  - NEVER store hidden mutable instance state alongside `state` inside a Riverpod notifier.
  - **Concurrency Guard for Async Mutations**: Mix in `AsyncActions<T>` (`lib/common/util/action_gate.dart`) and use `runAction(..., mode: ActionMode.drop | queue | restart)` instead of manually writing `state = const AsyncLoading(); state = await AsyncValue.guard(...)` so concurrency semantics, `build()` coordination, and `ref.mounted` checks are always explicit (`drop` with optional `dropWhileBuilding: true` for idempotent refresh/scan/wipe/reconnect, `queue` for likes/playlists, `restart` for latest-wins). For non-`AsyncNotifier` classes or services, use `ActionGate` directly. For custom state/progress managers, guard explicitly with `if (state.isLoading)` / `if (state.isRunning)`.
- **Strict Manager Isolation (No Cross-Manager `.notifier` Calls)**:
  - A manager must **NEVER** call `.notifier` on another manager (`ref.read(otherManagerProvider.notifier)...` is forbidden).
  - Calling `ref.watch(...)` on another provider inside a manager is permitted only when needed for pure derived state.
- **Selective Watching & `AsyncValue.when`**:
  - In widgets, use `.select(...)` on Riverpod providers to watch **only** the exact fields the widget needs.
  - Prefer `ref.watch(...).when(data: ..., loading: ..., error: ...)` over `switch` for `AsyncValue` rendering; `switch` is acceptable only when pattern matching has clear advantages over `.when`.
  - Avoid prop-drilling state through widget constructors (exception: `ListView.builder` / `GridView.builder` item widgets).
- **Off-Thread Parsing & `FutureBuilder`**:
  - Run heavy JSON/asset/metadata parsing off the UI isolate via `compute(...)` when appropriate.
  - For one-shot `Future`s in a `StatefulWidget`, store `late final Future<T> _future` in `initState()` and bind via `FutureBuilder<T>`.
- **Artwork Caching & Media Controls**:
  - Use the shared `appImageCacheManager` (`lib/common/util/image_cache_manager.dart`, rooted in `getWorkingDir()` so `file://` URIs work across Linux/Snap MPRIS, Windows SMTC, and macOS Now Playing).
  - Resolve remote and local artwork to cached `file://` URIs (or `null` on failure) before passing `MediaItem.artUri` to `audio_service`, avoiding `audio_service`'s hardcoded 404 console prints.
- **Reactive Service Streams (`StreamController`)**:
  - Prefer keeping services stateless or synchronously readable (no `ValueNotifier`/`ChangeNotifier` in services) when the owning Riverpod manager can update `state` directly after calling a service method (e.g. `LastfmService` / `ExposeManager`).
  - Try to avoid unnecessary `StreamController`s, but don't shy away from a broadcast `StreamController` with a sealed change-event type (`PlayerChange`, `SettingsChange`, `CastChange`) when a service genuinely needs to push asynchronous or cross-caller updates to multiple managers. Filter via typed `.whereType<...>()` extensions and close controllers in `@disposeMethod`.
- **Error Logging**:
  - Use `e.logError(context, tag: ..., trace: s)` from `lib/extensions/object_x.dart` in service `catch` blocks so transient HTTP/network failures (`404`, `429`, `502`/`503`/`504`, timeouts, offline) log compact warnings while unexpected errors keep full stack traces.

### 4. Modals & Bottom Sheets (`AdaptiveModal`)
- **Always use `AdaptiveModal`** (`lib/common/view/adaptive_modal.dart`) for confirmation, info, and form dialogs/bottom sheets — avoid raw `showDialog` or `showModalBottomSheet` in feature views.
- **Use built-in `onConfirm` & `onCancel` actions**: Do not place custom confirm/cancel/close buttons inside `content`.
- **Mind `showConfirm` default (`true`)**: For info, detail, or selection-list modals without a primary confirmation button, explicitly set `showConfirm: false`.
- **Simple async actions**: Pass the async callback directly to `onConfirm: () async => ...` (default `popOnDone: true`) so `AdaptiveModal` handles loading, `Success(value)`, and errors automatically.
- **Reactive / Form modals (`builder: (context, asBottomSheet)`)**:
  - Always pass `presentAsBottomSheet: asBottomSheet` to the inner `AdaptiveModal`.
  - When validating a form before closing, set `popOnDone: false` and use an untyped `AdaptiveModal(` / `AdaptiveModal<void>(` (avoid `AdaptiveModal<NonNullableType>` with a `void` `onConfirm`), then pop explicitly via `Navigator.of(context).pop(Success(result))`.

### 5. Code Generation & Testing
- Never hand-edit generated files (`*.g.dart`, `*.mocks.dart`, `lib/dependencies.config.dart`).
- After modifying `@riverpod`, `@injectable`, Drift tables, or `test/test_mocks/test_mocks.dart`, regenerate with:
  ```bash
  fvm dart run build_runner build
  ```
  (Use `--build-filter="<path>"` when regenerating a single target, e.g. `--build-filter="test/test_mocks/test_mocks.mocks.dart"`; `.gitattributes` enforces LF line endings for Dart/config files across Windows/Linux/macOS.)
- **Centralized Mocks & Test Scopes**:
  - Register all Mockito service mocks centrally in `test/test_mocks/test_mocks.dart` (`@GenerateNiceMocks` → single `test/test_mocks/test_mocks.mocks.dart`) — do **not** add per-test `@GenerateMocks` / `*_test.mocks.dart` files.
  - Prefer `test/test_scope_helper.dart` (`pushTestScope`, `popTestScope`, `testMock<T>()`) for GetIt test scoping and mock registration in new or refactored tests.
- **Zero Hallucination**: Never guess route IDs, design tokens, l10n keys, or Drift/service APIs — always verify them in the codebase first.
- **Pull Requests**: Always follow `.github/pull_request_template.md` and preserve the `### CI Build Options` checkboxes (`- [ ] Build Windows`, `- [ ] Build macOS`) when creating or editing PR descriptions.
- All tests must pass 100% green before finishing any task.

---

## Mandatory Verification Checklist After Changes

Before concluding any task, execute these checks in order:

1. **Static Analysis**:
   ```bash
   fvm flutter analyze --fatal-infos
   ```
   Must report `No issues found!`.
2. **Code Formatting**:
   ```bash
   fvm dart format --set-exit-if-changed .
   ```
   Must exit with code 0.
3. **Tests**:
   ```bash
   fvm flutter test
   ```
   Must pass 100% without failures.
