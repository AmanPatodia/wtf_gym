# Implementation Checklist

- [x] Inspect existing repositories and preserve unrelated generated app files.
- [x] Scaffold monorepo: `README.md`, `AI_LEDGER.md`, `ARCHITECTURE.md`, `DECISIONS.md`, `token_server/`, `shared/`, `guru_app/`, `trainer_app/`.
- [x] Implement shared models: `User`, `Message`, `CallRequest`, `SessionLog`, `RoomMeta`.
- [x] Implement service abstractions: `AuthService`, `ChatService`, `CallService`, `LogService`.
- [x] Implement SharedPreferences local storage and in-memory event stream.
- [x] Build Guru app for DK onboarding/profile, trainer assignment, home, chat, scheduler, requests, upcoming calls, and sessions.
- [x] Build Trainer app for Aarav login, home, members/CRM, chats, approval queue, and sessions.
- [x] Implement chat UX: list, unread badge, preview, relative timestamps, member blue/trainer red bubbles, typing, ticks, quick replies, empty state.
- [x] Implement scheduler: next 3 days, 30-minute slots, 140-char notes, no past time, conflict detection, approve/decline, system messages.
- [x] Implement 100ms-ready flow: token server, room metadata, pre-join, join, mute, video, flip, end, reconnect, session log.
- [x] Implement session logs: filters, latest first, detail modal, rating, notes.
- [x] Implement DevPanel: masked env, build info, last 20 structured logs.
- [x] Apply polished UI colors, 8pt spacing, loading/empty/error states, and 150-250ms transitions.
- [x] Add README setup/run/token/manual-review instructions and limitations.
- [x] Add architecture and decision records.
- [x] Add and run required tests.
- [x] Run formatting, linting, tests, and Android debug builds.
