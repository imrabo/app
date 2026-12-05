# ImRabo Flutter App

## Backend API configuration

The app uses the ImRabo customer API. Configure the absolute API base URL at build time.
The value must include the `/api/v1` prefix:

```bash
flutter run --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
flutter build apk --release --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
```

When the define is omitted, backend authentication/API operations remain disabled
rather than sending requests to a guessed host. Set the real deployment URL in
your local launch/build configuration or CI secrets/variables; do not commit
access tokens or credentials.

### Authentication and session handling

Customer authentication supports registration, email OTP verification, resend
verification, login, current-user lookup, session restore, refresh, logout,
logout-all, forgot password and reset password. Access tokens are kept in
platform secure storage. Refresh cookies are persisted by a cookie jar shared
between the API and refresh clients. Bearer credentials are attached only to
requests matching the configured API origin and base path.

The app does not expose administrator login or administrator-only CRUD through
the customer API facade.

### API facade

The typed backend facade covers the customer endpoints currently described by
the backend contract: teams/members/invitations, agents, sub-agent records,
conversations, messages, registered devices and subscriptions. The app registers
the current device after login and when an authenticated session is restored.

The backend spec uses string team IDs, but integer workspace, agent, conversation
and message identifiers. Keep the current local-first chat store until its IDs
and workspace/agent model are deliberately reconciled with the backend. Do not
coerce MongoDB ObjectId team IDs into numeric workspace IDs or claim that local
chat history is synchronized.

## Development

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
