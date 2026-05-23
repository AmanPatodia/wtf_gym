# Decisions

## ADR 001 - State management

Decision: use BLoC with MVVM.

Reason: the reviewer requested BLoC, explicit state/events, `go_router`, and MVVM. The implementation uses `flutter_bloc` with `AssessmentViewModel extends Bloc<AssessmentEvent, AssessmentState>`. Views dispatch through view-model methods, the view model emits immutable state, and navigation is handled by `go_router`.

## ADR 002 - Storage

Decision: SharedPreferences plus an in-memory event bus.

Reason: this is sufficient for a local-first assessment app, works on Android emulator/real device, needs no backend, and keeps review setup simple. The in-memory stream gives immediate live-feel updates within a process.

## ADR 003 - Dependency injection

Decision: use GetIt.

Reason: the reviewer requested GetIt instead of manual DI. `AssessmentServiceLocator.configure()` registers `SharedPreferences`, `LocalAssessmentRepository`, and an `AssessmentViewModel` factory. App bootstrap asks GetIt for the view model instead of constructing repositories inline.

## ADR 004 - RTC

Decision: isolate 100ms behind `CallService` and provide a local token server.

Reason: 100ms credentials and rooms are environment-specific secrets. The app models the real join lifecycle and declares the SDK dependency, while the local adapter keeps the manual script runnable without secrets. Production wiring is documented in `ARCHITECTURE.md`.
