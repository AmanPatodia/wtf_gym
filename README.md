# wtf_flutter_test

Two local-first Flutter apps for the DK/member and Aarav/trainer assessment.

## Structure

- `shared/` - domain models, local repositories, in-memory live bus, BLoC/MVVM state, go_router navigation, shared UI
- `guru_app/` - member app for DK
- `trainer_app/` - trainer app for Aarav
- `token_server/` - local 100ms token endpoint
- `AI_LEDGER.md` - implementation ledger
- `ARCHITECTURE.md` - system overview
- `DECISIONS.md` - ADRs

## Setup

```sh
cd /Users/amanpatodia/StudioProjects/guru_app/wtf_flutter_test
cp token_server/.env.example token_server/.env
cd guru_app && flutter pub get
cd ../trainer_app && flutter pub get
```

## Run

Terminal 1:

```sh
cd token_server
node server.js
```

Terminal 2:

```sh
cd guru_app
flutter run
```

Terminal 3:

```sh
cd trainer_app
flutter run
```

## Firebase live sync

Local mode is the default. To make `guru_app` and `trainer_app` share live state through Firebase:

1. Install Firebase CLI and FlutterFire CLI.
2. Run `flutterfire configure` in both `guru_app/` and `trainer_app/` for project `wtf-flutter-test-edc51`.
3. Ensure each app has its Android `google-services.json`.
4. Enable Cloud Firestore in Firebase Console.
5. Run each app with:

```sh
flutter run --dart-define=USE_FIREBASE=true
```

Firebase mode stores the assessment state in:

```txt
assessment_state/live
```

## One-command smoke checks

```sh
cd guru_app && dart format . ../shared && flutter analyze && flutter test
cd ../trainer_app && dart format . ../shared && flutter analyze && flutter test
```

## Manual reviewer script

1. Open `guru_app`, complete DK onboarding, and review the assigned trainer card.
2. Open chat and send a quick reply. Verify blue member bubbles, sent/read ticks, unread badge behavior, and last preview.
3. Schedule a call in the next 3 days with a note under 140 chars.
4. Open `trainer_app`, approve the request, and verify system messages are added.
5. Open upcoming calls in either app and enter pre-join.
6. Start the call. The local RTC adapter fetches `GET /token?userId=&role=` and shows the 100ms-ready room state.
7. Toggle mute, video, camera flip, and reconnect simulation.
8. End the call and verify a session log is created.
9. Filter sessions by All, Last 7 days, and This Month, then open a detail modal and update rating/notes.

## Environment

The token server reads:

- `HMS_APP_ACCESS_KEY`
- `HMS_APP_SECRET`
- `HMS_ROOM_ID`
- `PORT`

The app never stores secrets. Without env values, the server returns a clearly marked unsigned local development token so the UI flow remains reviewable offline.

## Known limitations

- The shared live bus is in-memory per process. Two separately launched mobile apps cannot share memory; persisted data remains local-first and deterministic. For a same-process demo or widget tests, events feel real-time.
- The call screen is wired through a 100ms-ready adapter and token server contract. Production joining with `HMSSDK.join` is documented in `ARCHITECTURE.md`; credentials and dashboard room setup are intentionally excluded from source.
- The uploaded Google Doc was not directly readable in this environment, so the implementation follows the prompt's non-negotiables and official 100ms/public package docs.
