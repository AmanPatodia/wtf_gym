# Architecture

`wtf_flutter_test` is a local-first monorepo with two Flutter applications using a shared package.

## Runtime

Both apps import `shared` and boot the same `WtfAssessmentApp` with a different `AppFlavor`:

- Guru app: DK/member, primary `#1769E0`
- Trainer app: Aarav/trainer, primary `#E50914`

The shared package contains:

- immutable domain models with hand-written JSON serialization
- abstract services: `AuthService`, `ChatService`, `CallService`, `LogService`
- `LocalAssessmentRepository` using SharedPreferences plus an in-memory `StreamController`
- `AssessmentServiceLocator` using GetIt for dependency registration and resolution
- `AssessmentViewModel`, a BLoC/MVVM boundary driven by explicit events and immutable state
- `go_router` route definitions for app navigation
- shared views/widgets for chat, scheduling, calls, logs, and DevPanel

## Feature-wise structure

The shared assessment feature is organized under `shared/lib/src/features/assessment/`:

- `domain/enums/` - app enums such as role, status, and filters
- `domain/models/` - `AppUser`, `Message`, `CallRequest`, `RoomMeta`, `SessionLog`
- `domain/repo/` - repository contracts
- `domain/services/` - service contracts
- `domain/validators/` - pure validation rules
- `data/repo_impl/` - local repository implementation
- `data/network/` - network-facing helpers such as token URI construction
- `data/di/` - GetIt service registration
- `application/bloc/` - BLoC events, immutable state, and view model
- `presentation/app/` - app bootstrap
- `presentation/router/` - go_router setup
- `presentation/pages/` - screen widgets
- `presentation/widgets/` - reusable UI widgets
- `utils/` - date/time and JSON helper functions

The old monolithic assessment file is now only a barrel export. The root `shared/lib/shared.dart` exports feature barrels so the apps import one stable package while the internals stay layer-oriented.

## State and navigation

State management uses `flutter_bloc`. `AssessmentViewModel` extends `Bloc<AssessmentEvent, AssessmentState>` and exposes service-style methods for the views while internally translating every user action into an event. This keeps MVVM boundaries easy to read:

- Model: `AppUser`, `Message`, `CallRequest`, `SessionLog`, `RoomMeta`
- ViewModel: `AssessmentViewModel` plus `AssessmentEvent` classes
- View: Flutter pages and widgets using `BlocBuilder`

Navigation uses `go_router` with separate branch routes per flavor.

## Firebase Mode

The app defaults to local mode. When launched with `--dart-define=USE_FIREBASE=true`, GetIt registers `FirebaseAssessmentRepository` instead of `LocalAssessmentRepository`.

Firebase mode uses Cloud Firestore document `assessment_state/live` as a simple shared live state document. This keeps the BLoC and UI unchanged while allowing the two installed apps to observe the same remote state. A more production-grade next step would split this single document into dedicated `chats`, `messages`, `callRequests`, and `sessions` collections.

## Local-first and live UX

State is seeded with DK and Aarav. Mutations are written to SharedPreferences and broadcast through the repository event stream. Inside one app process this gives instant live updates; across two app processes it behaves as local-first persisted mock data.

## 100ms strategy

The official 100ms Flutter docs describe joining with a user name and auth token, then calling `HMSSDK.join` with `HMSConfig`. The local app isolates that behind `CallService`. The included `token_server/` exposes:

```txt
GET /token?userId=&role=
```

With real `HMS_APP_ACCESS_KEY`, `HMS_APP_SECRET`, and `HMS_ROOM_ID`, the server returns a JWT-shaped auth token. In this assessment build, the Flutter UI uses a deterministic RTC adapter so reviewers can exercise pre-join, join, mute, video, camera flip, reconnect, end-call, and session-log creation without checking secrets into git.

To make the adapter fully live, replace the current simulated `joinRoom` body with:

1. Fetch `/token?userId=<id>&role=<member|trainer>`.
2. Build `HMSSDK`.
3. Add an `HMSUpdateListener`.
4. Create `HMSConfig(authToken: token, userName: user.name)`.
5. Call `hmsSDK.join(config: config)`.

The dependency is declared as `hmssdk_flutter: ^1.11.1` in both apps.

## Testing

Required tests are in both apps:

- message serialization/deserialization
- scheduler validation rejects past time
- session duration calculation
