# Feature Architecture Refactor Standard

Status: **mandatory for all feature work in this refactor PR**

This standard applies to every feature under `lib/features/`. Existing code is not grandfathered in: a feature is compliant only after its dependency direction, abstractions, BLoC events, reusable UI, and tests have been reviewed.

## 1. Required feature structure

Each feature must use the following boundaries (a layer may contain subfolders, but its ownership must remain clear):

```text
lib/features/<feature>/
  data/
    datasources/
    models/
    repositories/
      <feature>_repository_impl.dart
  domain/
    entities/
    repositories/
      <feature>_repository.dart
    usecases/
      <feature>_usecases.dart
      <feature>_usecases_impl.dart
  presentation/
    bloc/
      <feature>_bloc.dart
      <feature>_event.dart
      <feature>_state.dart
    screens/
    views/
    widgets/   # only feature-specific composition; use shared components for primitives
```

Do not create empty folders just to satisfy the tree. Every abstraction must represent a real responsibility and be covered by tests.

## 2. Layer responsibilities and dependency rule

- **Data** owns API/local data sources, serialization models, DTO mapping, and concrete repository implementations.
- **Domain** owns business entities, repository contracts, use-case contracts, and use-case implementations. It must not import Flutter, BLoC, Dio, SQLite, secure storage, or presentation/data implementation classes.
- **Presentation** owns screens/views, feature composition, BLoC, events, and states. It calls domain use cases; it must not call data sources or repository implementations directly.
- Dependencies point inward: presentation -> domain; data -> domain. Domain has no dependency on either outer layer.

## 3. Required two-part abstractions

Every feature operation that crosses the data boundary must be exposed through:

1. A domain repository contract: `<Feature>Repository`.
2. A data implementation: `<Feature>RepositoryImpl` implementing that contract.
3. A domain use-case contract: `<Feature>UseCases` (or a narrowly scoped use-case contract where that is clearer).
4. A domain use-case implementation: `<Feature>UseCasesImpl`, depending only on the repository contract.

Do not inject a repository implementation into a BLoC or screen. Do not let a use-case implementation depend on a concrete data source. Avoid a single generic "do everything" use case when separate operations have different business semantics.

## 4. Event-driven BLoC requirement

Every interactive feature must use a `Bloc<Event, State>` with explicit typed events and immutable states.

- User intent and external triggers are represented as events.
- Async work is performed by event handlers through domain use cases.
- Loading, success, empty, validation, and failure outcomes are represented in state.
- BLoCs must not resolve services from the service locator or import data-layer classes.
- Prevent stale async responses from overwriting a newer selection/request.
- Define concurrency behavior for search, refresh, submit, and destructive operations.
- Do not use `setState` or `FutureBuilder` as a substitute for feature state management. Local ephemeral presentation-only state may remain local where it does not own feature/business state.

## 5. Reusable component policy

Prefer shared components from `lib/core/theme/app_components.dart` (and shared tokens/icons) for common controls and presentation states.

- Do not create feature-specific buttons, text fields, search fields, cards, badges, status indicators, loading/empty/error states, confirmation dialogs, or bottom sheets when an existing shared primitive can express the behavior.
- Feature widgets may compose shared primitives into feature-specific layouts.
- Add a new shared primitive only when at least two real use cases need it, or when a documented accessibility/consistency requirement justifies it.
- Shared components must remain configurable through explicit parameters rather than feature-specific forks.
- Preserve domain-specific visual identity and branded artwork; reuse applies to common UI primitives, not to unique product content.

## 6. Dependency injection

Register repository contracts to their data implementations and use-case contracts to their implementations in the composition root/service locator. BLoCs receive use-case contracts through constructors. No feature BLoC or screen may call `locator<T>()` to obtain a data source, repository implementation, or service.

## 7. Required tests before a feature can be marked complete

A feature is **not complete** merely because its code compiles or a screen renders. The feature must have all applicable test conditions below written and passing:

### Domain/use-case tests
- Each use case delegates to the intended repository operation with correct arguments.
- Returned entities/results and void operations are handled correctly.
- Repository failures propagate or are translated according to the documented domain contract.
- Validation/business rules and edge cases are covered.

### Data/repository tests
- Each repository operation maps data-source responses to domain entities correctly.
- Serialization/deserialization, missing/null/malformed fields, and persistence behavior are covered.
- API/local data-source success, empty, and failure paths are covered.
- Secrets and sensitive values are not leaked into logs or non-secure persistence.

### BLoC tests
- Every event has tests for its expected state sequence.
- Initial/loading, success, empty, validation, and error states are covered where applicable.
- Retry/refresh and repeated submissions are covered.
- Concurrent or stale responses cannot corrupt current state.
- Destructive actions, cancellation, and selection changes are covered where applicable.

### Presentation/widget tests
- Main user journeys and all meaningful controls are tested.
- Loading, empty, error, disabled, validation, and confirmation states are tested.
- Light/dark theme, text scaling, keyboard/safe-area, and supported responsive breakpoints are tested where relevant.
- Accessibility semantics, labels, focus/tap behavior, and minimum target sizes are tested.

### Completion gate
A feature may be marked **Complete** only when:
1. All four architecture requirements are met.
2. All applicable test conditions above are present.
3. Relevant tests and analyzer checks pass on the current PR head.
4. Existing behavior and navigation are regression-tested.
5. Any platform-specific behavior is verified on supported builds/devices or explicitly remains an open verification item (in which case the feature is not fully complete).

A missing test is an implementation gap, not a reason to waive the gate.

## 8. Feature migration phases and initial audit

The following inventory is based on the current `ui-refactor/review` branch tree and initial source inspection. **Partial** means the feature needs a full dependency and test review; it is not a completion claim.

| Feature | Initial architecture observation | Status |
|---|---|---|
| Chat | Has data/domain/presentation, repository contract + implementation, use-case contract + implementation, and event BLoC. Review dependency purity, DI, data mapping, and add full test matrix. | Partial — audit/tests |
| Conversation | Has all principal layers, both abstraction pairs, and event BLoC. Review behavior, dependency purity, and add full test matrix. | Partial — audit/tests |
| MCP | Has data/domain/presentation, repository/use-case pairs, and event BLoC. Review all operations and test matrix. | Partial — audit/tests |
| Memory | Has data/domain/presentation and event BLoC; repository implementation exists. A use-case contract/implementation pair was not found in the initial inventory. | Non-compliant — refactor |
| Settings | Has data/domain/presentation and event BLoC; repository implementation exists. A use-case contract/implementation pair was not found in the initial inventory. | Non-compliant — refactor |
| Sub-agents | Has data/domain/presentation, repository implementation and use-case contract; verify/add use-case implementation and complete tests. | Partial — refactor |
| Auth | Auth screen directly calls a data-layer service and owns business flow in widget state; no domain repository/use-case pair or auth BLoC found. | Non-compliant — refactor |
| Activity | Screen directly loads/clears a local data source and owns filter/query/loading state; no feature data/domain/BLoC structure found. | Non-compliant — refactor |
| Connectors | Models/runtime/presentation exist, but no feature domain repository/use-case pair or feature event BLoC found. | Non-compliant — refactor |
| Marketplace | Presentation screen only in the initial inventory; no feature data/domain/BLoC structure found. | Non-compliant — assess scope and refactor |
| Devices | Device registration service only in the feature inventory; determine whether this is a feature or a domain service and route it through an owning feature. | Non-compliant — refactor |
| Splash | Screen/permission files call startup/auth dependencies; no dedicated data/domain/BLoC structure found. | Non-compliant — refactor |
| Storage | Screen directly accesses file system, preferences, path provider, and SQLite; no feature data/domain/BLoC structure found. | Non-compliant — refactor |
| Tools | Event BLoC exists, but it directly imports MCP data sources and service locator; no complete feature repository/use-case abstraction pair found. | Non-compliant — refactor |

## 9. Execution order

Migrate in dependency-aware phases, preserving public behavior and routes:

1. **Phase 11 — Architecture standard and audit:** establish this contract, inventory each feature, map current dependencies, and record required tests. No feature is marked complete by the audit alone.
2. **Phase 12 — Auth and device registration:** introduce domain contracts/use cases, data repository implementation, event BLoC, DI registration, and auth/device flow tests.
3. **Phase 13 — Activity and diagnostics:** introduce data/domain boundaries, use cases, event BLoC, reusable states/controls, and persistence/filter/clear tests.
4. **Phase 14 — Tools and MCP integration:** remove direct MCP data-source/service-locator dependencies from ToolsBloc; add/complete abstractions and event/state/retry/error tests.
5. **Phase 15 — Connectors and marketplace:** separate catalog/install/runtime contracts from presentation; add repository/use-case layers and lifecycle/security tests.
6. **Phase 16 — Storage and workspace:** move filesystem/preferences/database operations behind data sources/repository; add use cases, event BLoC, migration/backup/failure tests.
7. **Phase 17 — Splash/startup and permissions:** model startup/session/permission orchestration through domain use cases and event BLoC; test offline, restored session, denied permission, and routing outcomes.
8. **Phase 18 — Existing layered features:** complete strict compliance and test gates for chat, conversation, memory, settings, and sub-agents.
9. **Phase 19 — Architecture enforcement and final verification:** add static architecture checks where practical, run full analyzer/tests/builds, and publish per-feature completion evidence.

### Phase 12 implementation evidence (current status: incomplete)

- Auth now has a domain user entity, repository contract, use-case contract and implementation.
- The existing Dio/secure-storage auth service remains in the data layer; `AuthRepositoryImpl` adapts its data model to the domain entity and translates Dio failures into a domain `AuthFailure`.
- Device registration now has a domain repository contract, data implementation and use-case contract/implementation. Device registration is best-effort after successful login/session restore, preserving the previous behavior that device-sync failure must not invalidate authentication.
- `AuthBloc` handles login, registration, email verification/resend, password reset request/submit, session restore and logout through typed events and immutable states. The auth screen no longer resolves services or calls data-layer classes; it uses the route-provided BLoC and shared `AppButton`/`AppSurface` primitives. Form controllers and the current auth-mode selection remain local presentation state.
- DI registers repository contracts to implementations and the use-case contract to its implementation; the auth route provides a fresh BLoC instance.
- Splash session restore now calls the auth use-case and retains the local secure-token fallback on API failure. Startup orchestration still needs its own event-driven presentation boundary in Phase 17.

**Written test coverage (not yet executed):**
- Auth API service: email normalization, token persistence, current-user mapping, missing-token response and unconfigured API URL.
- Auth repository: data-to-domain mapping, device-registration best-effort behavior, no device registration when no session exists, session restoration and API error translation.
- Auth use cases: repository delegation, returned values, error propagation, verification/resend, password recovery/reset, session/local-session and logout.
- Auth BLoC: loading/success/failure, login authentication state, registration notice, verification failure, resend, password recovery/reset, logout and session restore.
- Auth screen: form validation, successful login navigation and registration-to-verification transition.
- Device repository/use cases: delegation and error propagation.

**Remaining Phase 12 gates:** execute all focused tests on the current PR head; add/fix any missing test conditions revealed by execution; run full Flutter analyze and regression suite; verify registration/verification/password-reset/login/logout against the staging API and supported Android/iOS builds. Until these pass, Phase 12 and both auth/device feature slices remain partial.

Phases are executed once in order. If a test exposes a defect in an earlier phase, fix it in the relevant phase and update its evidence; do not silently mark it complete.
