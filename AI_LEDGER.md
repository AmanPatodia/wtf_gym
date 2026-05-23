# AI Ledger

## 2026-05-23

- Inspected `/Users/amanpatodia/StudioProjects/guru_app` and sibling `/Users/amanpatodia/StudioProjects/guruapp`; found an existing generated Flutter app and an IDE-only sibling folder.
- Verified Flutter SDK availability after cache permission: Flutter 3.41.7 / Dart 3.11.5.
- Checked current 100ms Flutter guidance and package metadata: `hmssdk_flutter` latest stable reported as `1.11.1`; Flutter docs describe joining with `HMSSDK`, `HMSConfig`, and an auth token from a token service.
- Created `wtf_flutter_test` monorepo with `guru_app`, `trainer_app`, `shared`, and `token_server`.
- Implemented shared domain models: user, message, call request, session log, and room metadata.
- Implemented service abstractions and local-first repository with in-memory event stream and SharedPreferences persistence.
- Implemented the first shared app shell for Guru and Trainer flavors.
- Added chat, scheduling, request approval/decline, upcoming calls, call controls, session logs, and DevPanel UI.
- Added model/service tests for message JSON, past-time scheduler validation, and session duration.
- Ran `dart format shared guru_app trainer_app`; no remaining formatting changes after final pass.
- Ran `flutter test` in `guru_app`; all 3 required tests passed.
- Ran `flutter test` in `trainer_app`; all 3 required tests passed.
- Ran `flutter analyze` in both apps; no issues found.
- Built Android debug APKs for both apps with `hmssdk_flutter`; both builds succeeded.
- Adjusted the local token server to bind to `127.0.0.1` for reviewer machines and sandbox-friendly local testing.
- Smoke-tested `GET /token?userId=dk&role=member`; received local-dev token JSON successfully.
- Refactored state management from Riverpod/ChangeNotifier to `flutter_bloc` with `AssessmentEvent` classes, immutable `AssessmentState`, and an `AssessmentViewModel` MVVM boundary.
- Replaced tab-only local navigation with `go_router` routes for Guru and Trainer branches.
- Ran `flutter pub get` in both apps after replacing Riverpod with `flutter_bloc` and `go_router`.
- Ran `flutter analyze` and `flutter test` in both apps after the refactor; both apps passed with no analyzer issues and all required tests green.
- Built Android debug APKs for both apps after the refactor; both builds succeeded.
- Fixed missing imports in `shared/lib/shared.dart` for `flutter_bloc`, `go_router`, and `shared_preferences`, then ran `flutter analyze` directly in `shared`, `guru_app`, and `trainer_app`; all passed with no issues.
- Reorganized the shared package under `shared/lib/src/features/assessment/` with domain, data, application, and presentation barrel exports for a feature-wise clean architecture surface.
- Added GetIt dependency injection through `AssessmentServiceLocator`; app bootstrap now resolves `AssessmentViewModel` from GetIt instead of manually constructing repository dependencies.
- Ran `flutter pub get`, `dart format`, `flutter analyze` for shared/Guru/Trainer, and required tests for both apps after the clean architecture and GetIt refactor; all passed.
- Built Guru Android debug APK after the refactor; Trainer build recheck was blocked by denied escalation, while analyze/tests for Trainer passed.
- Split the previous monolithic assessment implementation into feature-wise files: domain enums/models/repo/services/validators, data repo implementation/network/DI, application BLoC files, presentation app/router/pages/widgets, and utils.
- Replaced `assessment.dart` with a small barrel export so code is no longer concentrated in one hard-to-read file.
- Ran `dart format`, `flutter analyze` for shared/Guru/Trainer, and required tests for both apps after modularization; all passed.
- Android debug build recheck after modularization was blocked by denied escalation; sandboxed build attempt failed because Flutter SDK cache writes are not permitted without approval.
- Activated FlutterFire CLI locally, but Firebase project configuration was blocked because Firebase CLI was not installed. The official installer failed due sudo requirements, and the standalone binary downloaded to `/private/tmp/firebase` could not run in this runtime (`bad CPU type in executable`).
- Added Firebase-ready wiring manually: Firebase dependencies, optional `USE_FIREBASE` startup initialization, `FirebaseAssessmentRepository`, GetIt switch, Firestore rules/index files, and README setup instructions for project `wtf-flutter-test-edc51`.
- Ran `flutter pub get`, `dart format`, `flutter analyze` for shared/Guru/Trainer, and required tests for both apps after Firebase-ready wiring; all passed. Android build recheck was blocked by denied escalation.
- Refocused on the assessment UI requirements: added first-run onboarding/login, role badges, polished Material theme, Guru action cards, Trainer home tiles, floating DevPanel access, exact chat empty copy + Say hi CTA, assessment quick replies, request sent toast, decline reason modal, status chips, and cleaner session/call empty states.
- Ran `dart format`, `flutter analyze` for shared/Guru/Trainer, and required tests for both apps after UI cleanup; all passed.
