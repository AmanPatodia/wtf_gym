# Assessment Feature

The assessment feature follows a feature-wise clean architecture shape:

- `domain/` exposes entities, enums, validators, and service contracts.
- `data/` exposes the local repository and GetIt service locator.
- `application/` exposes BLoC events, immutable state, and `AssessmentViewModel`.
- `presentation/` exposes Flutter pages and the app shell.

The current implementation is intentionally compact for the assessment, with
barrel files defining the intended layer boundaries and import surface.
