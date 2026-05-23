# AI Ledger

## 2026-05-23

- Inspected `/Users/amanpatodia/StudioProjects/guru_app` and sibling `/Users/amanpatodia/StudioProjects/guruapp`; found an existing generated Flutter app and an IDE-only sibling folder.
- Verified Flutter SDK availability after cache permission: Flutter 3.41.7 / Dart 3.11.5.
- Checked current 100ms Flutter guidance and package metadata: `hmssdk_flutter` latest stable reported as `1.11.1`; Flutter docs describe joining with `HMSSDK`, `HMSConfig`, and an auth token from a token service.
- Created `wtf_flutter_test` monorepo with `guru_app`, `trainer_app`, `shared`, and `token_server`.
- Implemented shared domain models: user, message, call request, session log, and room metadata.
- Implemented service abstractions and local-first repository with in-memory event stream and SharedPreferences persistence.
- Implemented Riverpod-powered shared app shell for Guru and Trainer flavors.
- Added chat, scheduling, request approval/decline, upcoming calls, call controls, session logs, and DevPanel UI.
- Added model/service tests for message JSON, past-time scheduler validation, and session duration.
- Ran `dart format shared guru_app trainer_app`; no remaining formatting changes after final pass.
- Ran `flutter test` in `guru_app`; all 3 required tests passed.
- Ran `flutter test` in `trainer_app`; all 3 required tests passed.
- Ran `flutter analyze` in both apps; no issues found.
- Built Android debug APKs for both apps with `hmssdk_flutter`; both builds succeeded.
- Adjusted the local token server to bind to `127.0.0.1` for reviewer machines and sandbox-friendly local testing.
- Smoke-tested `GET /token?userId=dk&role=member`; received local-dev token JSON successfully.
