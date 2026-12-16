# REDCap-compatible Mobile Workspace — v0.1.0

Independent Android-first Flutter source prototype, not an official REDCap release. Synthetic data only. Do not deploy with participant data. Original code, no Vanderbilt code or logo copied.

## Implemented in source (not yet compiled)
- REDCap palette sampled from supplied v5.31.8 APK: maroon #800000; red #BB1718; Material 3, system/light/dark theme.
- Five navigation destinations, project pages, record search and settings.
- Two synthetic project definitions, restricted metadata-driven form renderer (text, notes, dropdown, radio, yes/no and true/false), single-condition branching, nested visibility and required checks. Hidden values are retained; unsupported/cyclic logic fails closed. No general REDCap form parity.
- Explicit save draft, edit, complete and queue. Transactional SQLite record/outbox/audit writes using SQLCipher plugin and an OS secure storage generated key. Encryption is configured, not device-verified. Uncommitted changes are not crash recoverable. No offline login implemented.
- Local simulation of sync acknowledgement, optionally when returning to workspace after editing or resuming app. No network uploads/downloads of records. No connectivity-triggered background worker.
- Explicit HTTPS read-only REDCap staging project/metadata probe. It neither imports metadata into the form renderer nor retains the token. No automatic dictionary updates.
- Unit-test source for limited form engine and integration contract notes.

## Build on Windows
1. Install Flutter stable (3.35+ with Dart 3.9+), Android Studio, Android SDK and JDK as required by Flutter. Android minimum target proposed: API 24. See https://docs.flutter.dev/platform-integration/android/setup .
2. Add Flutter to PATH; run `flutter doctor -v` and resolve Android toolchain issues; accept SDK licenses with `flutter doctor --android-licenses`.
3. Extract ZIP. In PowerShell from this folder run `powershell -ExecutionPolicy Bypass -File .\build_android.ps1` (only if you trust and have reviewed the script). It generates a standard Flutter Android scaffold in `generated_android`, copies source, configures manifest, resolves dependencies, analyzes, runs tests and attempts a debug APK build.
4. Output if build succeeds: `generated_android\build\app\outputs\flutter-apk\app-debug.apk`. Install on a test device or run `flutter run` from generated_android with device connected.
5. For subsequent builds use the generated project; do not overwrite existing local edits with the scaffold script.

The ZIP is a scaffold generator + source, not a complete pre-generated Gradle project. Dependency resolution and build need internet. Dependency pins and plugin configuration require first-build verification. Debug builds are for development only; no production signature is included.

## Try the prototype
Open Projects → Screening demonstration → New record. Use a fictitious alias; select an age band and Yes for screening; observe referral controls appear. Save draft and reopen, then complete & queue. Open Sync to simulate acknowledgment; this changes only the local demo database. Try Profile → Staging API connectivity using a synthetic REDCap project API URL and token. This probe performs two read-only API calls; it does not connect the local demo to the server.

## Known limitations / next release gates
No APK or Android emulator available in the creation environment; no Dart analyzer, tests, device encryption verification or REDCap API calls executed. No actual External Module implementation, desktop credential authentication, permissions enforcement, live sync, server conflict resolution, metadata migration, longitudinal or repeating forms, calculations, action tags, attachments, translated forms or extension integration. The theme choice is verified against original APK stylesheet values, not an official branding approval. No app-store deployment. See docs/INTEGRATION.md for next steps.
