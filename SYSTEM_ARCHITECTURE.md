# MedRAG System Architecture

## 1. Purpose and Scope

This document describes the internal architecture of the MedRAG mobile client, including runtime composition, module boundaries, data flow, persistence strategy, integration points, and extension paths for production backend RAG services.

The scope covers the Flutter application in this repository. The external RAG backend is treated as an upstream dependency and is documented as an integration contract.

## 2. Architectural Style

The app follows a layered feature architecture with BLoC-driven state management:

- Presentation layer
  - Flutter pages/widgets
  - Feature-specific BLoCs
  - Event -> State transitions
- Domain layer
  - Entities
  - Repository contracts
  - Use cases (primarily in auth)
- Data layer
  - Repository implementations
  - Remote data sources (Firebase, HTTP)
  - Local cache (Hive)

This style supports:

- Isolated feature development
- Testability via repository abstraction
- Clear separation between UI and infrastructure dependencies

## 3. Runtime Composition

### 3.1 Entry Point

`lib/main.dart` performs bootstrap in strict order:

1. `WidgetsFlutterBinding.ensureInitialized()`
2. `Firebase.initializeApp(...)`
3. `Hive.initFlutter()`
4. Open boxes (`settings`, `user_box`, `history_box`, `profile_box`)
5. Launch `MedRagApp`

### 3.2 Dependency Wiring

`lib/app/app.dart` composes the graph:

- Creates concrete data sources
- Creates repository implementations
- Injects repositories using `MultiRepositoryProvider`
- Injects BLoCs using `MultiBlocProvider`

BLoCs currently instantiated at root:

- `AuthBloc`
- `QueryBloc`
- `HistoryBloc`
- `ProfileBloc`

This root-level wiring keeps feature modules independent from global app bootstrap details.

## 4. Navigation Architecture

`lib/app/router.dart` uses `go_router`.

### 4.1 Route Types

- Standalone routes
  - `/splash`
  - `/onboarding`
  - `/login`
  - `/register`
  - `/forgot-password`
  - `/query/:id`
  - `/profile/edit`
- Shell route with bottom navigation
  - `/query`
  - `/history`
  - `/profile`

### 4.2 Shell Container

The shell route renders `HomePage`, which owns the top app bar and bottom tab navigation while switching child pages by route.

## 5. Feature-Level Architecture

## 5.1 Auth Feature

Responsibilities:

- Login/registration/password reset/logout
- Session identity via Firebase Auth
- Local auth snapshot persistence in Hive (`user_box`)

Flow:

1. UI dispatches auth event to `AuthBloc`
2. Bloc executes use case
3. Use case calls auth repository
4. Repository calls Firebase auth data source
5. Repository persists user snapshot to Hive
6. Bloc emits success/error state

Key implementation notes:

- Secure storage is nullable in current setup
- User persistence uses JSON maps (not typed Hive adapters)

## 5.2 Profile Feature

Responsibilities:

- Load and update profile data
- Sync critical fields to Firebase Auth (`displayName`, `email`)
- Upload profile image to Firebase Storage

Source of truth:

- Firestore document: `profiles/{uid}` (database ID: `meddb`)

Fallback behavior:

- If Firestore is unavailable on read, profile defaults are derived from current Firebase Auth user where possible

Avatar flow:

1. User taps avatar in Edit Profile
2. Image selected via `image_picker`
3. `AvatarChanged` event dispatched
4. Data source uploads image to Storage path
   - `users/{uid}/avatar_<timestamp>.<ext>`
5. Download URL returned
6. Bloc writes updated profile (with avatar URL) back to Firestore
7. UI re-renders with network image

Profile update flow:

1. Edit form emits `ProfileUpdatedEvent`
2. Repository maps entity to model
3. Data source syncs display name/email to Firebase Auth
4. Data source merges profile JSON in Firestore
5. Updated profile emitted to UI

## 5.3 Query Feature

Responsibilities:

- Accept user questions
- Send to backend query endpoint
- Render AI answer and citations
- Cache query history via repository

Current backend integration stage:

- API call exists in query remote data source
- Explicit placeholder request builder and response parser are implemented
- Temporary fallback response is generated when backend is unavailable

Submit flow:

1. User enters question
2. `QuerySubmitted` event dispatched
3. Bloc appends user message immediately
4. Repository `submitQuery` invoked
5. Remote data source performs HTTP `POST /query/submit`
6. Response parsed into `QueryModel`
7. Bloc appends AI message with optional sources

## 5.4 History Feature

Responsibilities:

- Retrieve query history
- Delete entries
- Clear full history

Data strategy:

- Remote-first fetch
- On remote failure, fallback to Hive `history_box`

## 6. Data Models and Contracts

## 6.1 Core Entities

- `UserEntity`
  - identity and account-level metadata
- `ProfileEntity` extends `UserEntity`
  - adds profile-specific fields (`bio`, `phone`, usage counters)
- `QueryEntity`
  - question, answer, sources, timestamps

## 6.2 Serialization

Models support JSON serialization and are used for both remote IO and local cache payloads.

Notable implementation detail:

- Hive uses untyped boxes with JSON maps, avoiding adapter generation complexity at the current stage.

## 7. Persistence Architecture

## 7.1 Firebase

- Auth
  - user identity
- Firestore
  - profile document storage
- Storage
  - media (avatar images)

## 7.2 Local Cache (Hive)

Boxes:

- `settings`
- `user_box`
- `history_box`
- `profile_box` (opened; current profile source is Firestore)

Cache intent:

- Improve resilience and offline behavior for selected flows
- Retain local snapshots between app launches

## 8. Networking Architecture

`DioClient` centralizes HTTP configuration.

Config dimensions:

- Base URL from API constants
- Connection/receive timeouts
- Optional auth interception via interceptor layer

Current endpoint map (`ApiConstants`):

- `/auth/login`
- `/auth/register`
- `/auth/logout`
- `/user/profile`
- `/query/submit`
- `/query/history`

RAG contract placeholder lives in query remote data source, not in presentation logic, keeping backend concerns isolated.

## 9. Error Handling Strategy

Pattern used across layers:

- Data source throws typed `ServerException` (or similar)
- Repository maps to `Failure` objects
- BLoC emits error states with human-readable messages
- UI surfaces failures via dedicated views/snackbars

Benefits:

- Consistent user messaging
- Infrastructure-level exceptions do not leak directly to UI

## 10. Security and Identity Considerations

Current security posture:

- Firebase Auth protects account identity
- Firestore/Storage security should enforce `request.auth != null` and uid-scoped access patterns
- Profile email update may require recent login; explicit handling is implemented

Recommended hardening:

- Enforce strict Firestore/Storage rules by user UID ownership
- Add token refresh and stale session handling for backend API calls
- Implement secure storage for auth/session artifacts where needed

## 11. Scalability and Evolution Path

## 11.1 Backend RAG Integration Hardening

To move from placeholder to production:

1. Define final request schema (session/user context, retrieval options, model settings)
2. Define typed response schema (answer, citations, confidence, trace IDs)
3. Add request/response versioning
4. Add retry/backoff and idempotency semantics

## 11.2 Offline and Sync

Potential next steps:

- Expand profile cache and conflict resolution policy
- Introduce queued writes for intermittent networks
- Add stale-while-revalidate strategy for history

## 11.3 Observability

Recommended additions:

- Structured logging around query lifecycle
- Performance timing (TTFB, total response latency)
- Non-PII error telemetry and crash reporting

## 12. Decision Log (Current)

- Firebase selected for auth/profile/storage to unblock backend dependency
- Feature-first architecture retained for maintainability
- Query backend isolated behind data source abstraction
- JSON-based Hive storage used to avoid adapter friction during rapid iteration

## 13. Key Extension Points

- Query backend request/response mapping
  - `lib/features/query/data/datasources/query_remote_datasource.dart`
- API environment configuration
  - `lib/core/constants/api_constants.dart`
- Router auth guards
  - `lib/app/router.dart` redirect hook is already scaffolded
- Profile schema evolution
  - profile model/entity/data source

## 14. Known Limitations

- Query backend still uses placeholder fallback when service is unavailable
- Auth redirects/route guards are not yet enforced in router
- Some advanced profile media behaviors (crop/compress/delete old avatar) are not yet implemented

## 15. Environment Reproducibility and Strict Setup

To ensure deterministic setup across environments:

1. Pin tooling versions in CI
  - Flutter channel and version
  - Android compile SDK/build tools
  - Xcode version (if iOS build is required)
2. Fail fast in CI on `flutter doctor` issues
3. Enforce `flutter pub get` and lockfile consistency before build
4. Provision Firebase resources before app bootstrap testing
5. Apply Firestore/Storage security rules as part of environment bootstrap

Recommended CI gates:

- `flutter analyze`
- `flutter test`
- `flutter build apk --debug` (or platform equivalent)

## 16. Python Backend Integration Architecture

This client is designed so backend integration happens mostly in data-source boundaries.

Concrete contract file:

- `BACKEND_CONTRACT_SPEC.yaml`

### 16.1 Query Integration Boundary

Primary integration point:

- `lib/features/query/data/datasources/query_remote_datasource.dart`

Contract surfaces:

- `_buildRagRequest(question)`
- `_parseRagResponse(data, fallbackQuestion)`

Design intent:

- Keep transport/schema changes out of UI/BLoC layers
- Allow Python backend evolution without presentation rewrites

### 16.2 Full Firebase-to-Python Migration Boundary

If replacing Firebase entirely, update these data sources:

- Auth data source
  - `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- Profile data source
  - `lib/features/profile/data/datasources/profile_remote_datasource.dart`
- Query data source
  - `lib/features/query/data/datasources/query_remote_datasource.dart`

Keep these stable:

- BLoCs
- Repository interfaces
- UI pages/widgets

This is possible because the architecture already follows repository abstraction.

### 16.3 Suggested Python API Topology

- Auth service
  - `/auth/login`
  - `/auth/register`
  - `/auth/logout`
- Profile service
  - `GET /user/profile`
  - `PUT /user/profile`
  - `POST /user/profile/avatar`
- RAG service
  - `POST /query/submit`
  - `GET /query/history`

### 16.4 Token Strategy

Recommended for Python backend:

- Access token (short TTL) + refresh token (long TTL)
- Store tokens via secure storage and inject through Dio interceptor
- Handle token refresh and request replay in interceptor layer

### 16.5 Operational Recommendations

- Return stable response schemas with explicit versioning
- Include trace IDs in API responses for debugging
- Add request timeout/retry policy per endpoint criticality
- Add server-side rate limits on query endpoints

## 17. Summary

MedRAG currently provides a production-oriented client architecture with clean boundaries, Firebase-backed identity/profile capabilities, and a prepared integration seam for external RAG services. The codebase is positioned for incremental backend integration without large presentation-layer rewrites.
