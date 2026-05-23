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
- Riverpod providers and a `ChangeNotifier` app controller
- shared views/widgets for chat, scheduling, calls, logs, and DevPanel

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
