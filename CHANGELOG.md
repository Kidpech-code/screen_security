## Unreleased

## 1.2.0 - 2026-12-22

- Android: `FLAG_SECURE` is applied again when the Activity is recreated or
  reattached after a configuration change, so protection no longer silently drops
  while Dart still considers it enabled.
- Android: supports AGP 9 built-in Kotlin. The plugin no longer applies the Kotlin
  Gradle Plugin or pins AGP/KGP in a `buildscript` block, sets the JVM target with
  `kotlin { compilerOptions }`, compiles against SDK 36, and drops the unused
  manifest `package` attribute (#35).
- iOS: finds the Flutter view through `FlutterPluginRegistrar.viewController`, so
  add-to-app hosts and apps whose root is a navigation or tab controller work.
  The secure layer is inserted where the Flutter view was and the view is put back
  there on `disable()`. The window lookup remains as a fallback.
- iOS: `enable()` now fails closed with `SECURE_LAYER_UNAVAILABLE` when UIKit's
  secure text-field layer cannot be found, instead of attaching to an unprotected
  view and reporting success.
- iOS: adds Swift Package Manager support. Sources and the privacy manifest moved
  to `ios/screen_security/Sources/screen_security/`; CocoaPods keeps working.
  The podspec now declares Swift 5.9.
- Raised the minimum supported SDKs to Flutter 3.44.0 and Dart 3.12.0, which the
  changes above require. Older SDKs keep resolving 1.1.3.

## 1.1.3 - 2026-10-22

- Kept example localization dependencies compatible with the pinned Flutter
  3.44.6 SDK instead of requiring an incompatible `intl` version.
- Updated Kotlin to 2.4.20, Mockito to 5.24.0, the example Android Gradle
  Plugin to 9.4.1, Gradle to 9.8.0, and the pinned Java setup action to 6.0.1.
- No public API, minimum supported platform, privacy, or screen-capture
  behavior changed.

## 1.1.2 - 2026-09-05

- Restored Android build compatibility for apps using the declared Flutter
  3.3.0 consumer floor while retaining compile SDK 34 compatibility for current
  AndroidX dependencies.
- Updated pinned GitHub Actions revisions and Android/example development
  tooling.
- Removed an unused example dependency and excluded Finder custom-icon metadata
  from package archives.
- No public API or screen-capture behavior changed.

## 1.1.1 - 2026-07-18

- Fixed iOS window resolution: a present app delegate with a nil `window` no
  longer short-circuits the scene-based window lookup, so `enable()` works in
  scene-based hosts instead of failing with `NO_WINDOW`.
- Added a real iOS enable/disable cycle against the test host window while
  preserving regression coverage for the `NO_WINDOW` error contract.
- Aligned README, API documentation, and CocoaPods metadata with the
  best-effort security claims policy.
- Documented that macOS iPhone Mirroring remained visible on the tested iOS
  26.5.2 device and is not a supported protection boundary.
- Integration tests now disable protection in `tearDown` per testing policy.
- Added professional engineering, contribution, security, and release policies.
- Added CI gates for Dart, Flutter, Android, iOS, and package validation.
- Added trusted-publishing automation for version tags.
- Clarified that screen-capture protection is defense in depth, not a security boundary.
- Fixed the iOS native test target so it compiles against the plugin initializer.
- Updated the example project metadata and native host scaffolding for Flutter 3.44.6.

## 1.1.0

- Added internationalization (i18n) to the example app using `gen-l10n`.
- Example app now supports English (`en`) and Thai (`th`) locales.
- Replaced all hardcoded UI strings in the example app with `AppLocalizations` generated getters.
- Improved error handling in the example app: errors are shown via `SnackBar` (mounted-safe) instead of inline state.
- Added Known Issues section to README: AGP bug with Thai Buddhist Calendar locale during Android builds.

## 1.0.0

- Initial release.
- Added best-effort screenshot and screen-recording protection on iOS and Android.
- Android: `FLAG_SECURE` via `ActivityAware` interface.
- iOS: Secure `UITextField` layer injection without replacing the application window.
- Simple `enable()` / `disable()` Dart API.
