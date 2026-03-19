# RickAndMorty

A SwiftUI iOS app that lists Rick & Morty characters, supports search + filters, pagination, and detail view.

## How to Run

1. Open `RickAndMorty.xcodeproj` in Xcode.
2. Select the `RickAndMorty` scheme.
3. Choose an iOS Simulator.
4. Run with `⌘R`.

## Requirements

- Xcode 26.3+ (or compatible with Swift 5 and SwiftUI Observation macros).
- iOS Simulator runtime installed.
- Internet connection (data comes from `https://rickandmortyapi.com/api/`).

## Architecture Choice and Why

This project follows a **layered Clean Architecture style**:

- `Presentation`: SwiftUI views + ViewModels (`@Observable`) for UI state and user interactions.
- `Domain`: entities, repository contracts, and use cases (business rules, framework-agnostic).
- `Data`: API client, DTOs, and repository implementation.
- `App`: app wiring, configuration, and dependency setup.

Why this approach:

- Keeps UI, business logic, and networking concerns separated.
- Improves testability by programming against protocols in `Domain`.
- Makes future changes easier (swap API implementation, add persistence, etc.).
- Supports scalability as features grow.

## Dependency Injection (DI)

DI is done with constructor injection + protocol abstractions:

- ViewModels receive use case protocols (for example, `FetchCharactersUseCase`).
- Repository implementations receive `APIClient` protocol instances.
- `AppContainer` builds concrete objects and wires dependencies at app startup.
- Configuration values (like `API_BASE_URL`) are provided from `Info.plist` through `AppConfigManager`.

Benefits:

- Easy mocking/spying in tests.
- Reduced coupling between layers.
- Clear ownership of object creation.

## What Was Tested and Why

Unit tests cover critical behavior:

- `CharacterRepositoryTests`
  - Decoding success path.
  - Mapping API payload into domain models.
  - Handling `404` “nothing here” as empty results.
  - Failure behavior on malformed payloads.
- `CharacterListViewModelTests`
  - Initial load flow.
  - Pagination flow.
  - Filter changes resetting pagination.
  - Query sequence correctness.
- `CharacterDetailViewModelTests`
  - Initial load behavior.
  - Retry flow after failure.
- `AppConfigManagerTests`
  - Valid config loading from bundle.
  - Error behavior for missing/invalid values.

Why these tests:

- They validate the app’s main user flows.
- They protect business behavior from regressions.
- They verify error handling paths, not only happy paths.

## Observability and Security Notes

Observability:

- UI state is explicit in ViewModels (`loading`, `loaded`, `empty`, `error`).
- Errors are surfaced as user-readable messages.
- Tests verify state transitions to ensure predictable behavior.

Security:

- API communication uses HTTPS.
- Environment/config values are externalized via build settings + plist keys.
- No secrets are hardcoded in source for this public API use case.
- Network abstraction (`APIClient`) makes it easier to add stricter controls later (certificate pinning, request signing, etc.).

## What I Would Improve Next

1. Add image caching strategy beyond default `AsyncImage` behavior.
2. Add request retry policy + exponential backoff for transient network errors.
3. Add structured logging/telemetry (network timings, error rates).
4. Add UI tests for main flows (list, filters, detail).
5. Add snapshot tests for key screens/states.
6. Introduce offline cache (local persistence) for better resilience.
7. Expand dependency configuration using per-environment `.xcconfig` wiring end-to-end.
8. Improve accessibility audits (VoiceOver labels, dynamic type edge cases).
