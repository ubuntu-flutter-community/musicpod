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
- **Strict Manager Isolation (No Cross-Manager `.notifier` Calls)**:
  - A manager must **NEVER** call `.notifier` on another manager (`ref.read(otherManagerProvider.notifier)...` is forbidden).
  - Calling `ref.watch(...)` on another provider inside a manager is permitted only when needed for pure derived state.
- **Selective Watching & `AsyncValue.when`**:
  - In widgets, use `.select(...)` on Riverpod providers to watch **only** the exact fields the widget needs.
  - Prefer `ref.watch(...).when(data: ..., loading: ..., error: ...)` for `AsyncValue` rendering.
  - Avoid prop-drilling state through widget constructors (exception: `ListView.builder` / `GridView.builder` item widgets).
- **Off-Thread Parsing & `FutureBuilder`**:
  - Run heavy JSON/asset/metadata parsing off the UI isolate via `compute(...)` when appropriate.
  - For one-shot `Future`s in a `StatefulWidget`, store `late final Future<T> _future` in `initState()` and bind via `FutureBuilder<T>`.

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
- After modifying `@riverpod`, `@injectable`, Drift tables, or `@GenerateMocks` annotations, regenerate with:
  ```bash
  fvm dart run build_runner build
  ```
- Use `@GenerateMocks` / `mockito` for service mocks in tests.
- **Zero Hallucination**: Never guess route IDs, design tokens, l10n keys, or Drift/service APIs — always verify them in the codebase first.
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
