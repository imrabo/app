## Backend API and customer authentication

The Flutter app uses the same customer API contract as ImRabo Desktop. Configure
the API base URL at build time (the value must include the `/api/v1` prefix):

```bash
flutter run --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
flutter build apk --release --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
```

Do not commit credentials or access tokens. Access tokens are stored using
platform secure storage. The rotating refresh token remains an HttpOnly cookie
managed by the persistent cookie jar. Bearer tokens are attached only to
requests targeting the configured ImRabo API origin.

Customer auth includes registration, email verification, login, session restore,
refresh, logout, forgot-password and reset-password. The authenticated API
facade covers the backend's currently exposed customer endpoints for teams,
agents, connectors, conversations, messages, devices and subscriptions.
Administrator-only APIs are intentionally excluded.

The app retains its local-first data stores. Remote synchronization should only
be enabled for features whose backend contract and identifiers match the local
models; in particular, the current backend requires numeric workspace, agent
and conversation IDs while team IDs are MongoDB ObjectId strings. Do not
coerce team IDs into numeric workspace IDs.

# Imrabo

## Backend API and customer authentication

The Flutter app uses the same customer API contract as ImRabo Desktop. Configure
the API base URL at build time (the value must include the `/api/v1` prefix):

```bash
flutter run --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
flutter build apk --release --dart-define=IMRABO_API_BASE_URL=https://your-api-host/api/v1
```

Do not commit credentials or access tokens. Access tokens are stored using
platform secure storage. The rotating refresh token remains an HttpOnly cookie
managed by the persistent cookie jar. Bearer tokens are attached only to
requests targeting the configured ImRabo API origin.

Customer auth includes registration, email verification, login, session restore,
refresh, logout, forgot-password and reset-password. The authenticated API
facade covers the backend's currently implemented customer endpoints for teams,
agents/sub-agents, conversations, messages, devices and subscriptions.
Administrator-only APIs are intentionally excluded.

The app retains its local-first data stores. The backend currently does not
expose complete customer APIs for providers, model profiles, MCP servers or
memory documents. Its connectors router is mounted but does not yet define
connector CRUD endpoints. Those features therefore remain local/catalog-backed
rather than being represented as working cloud APIs.

The current backend requires numeric workspace, agent and conversation IDs,
while team IDs are MongoDB ObjectId strings. Do not coerce team IDs into
numeric workspace IDs. Remote chat synchronization needs a consistent
workspace/agent identifier contract before it can safely replace local storage.


Imrabo is an AI assistant application for mobile devices.

## Screenshots

The following screenshots show the current mobile application experience.

| Splash screen | Home screen |
| --- | --- |
| ![Splash screen](assets/screenshots/SplashScreen.jpeg) | ![Home screen](assets/screenshots/HomeScreen.jpeg) |

| Conversations drawer | AI provider configuration |
| --- | --- |
| ![Conversations drawer](assets/screenshots/HomeScreenDrawerOfConversations.jpeg) | ![AI provider configuration](assets/screenshots/AIProviderConfigScreen.jpeg) |

| Agent configuration | Settings |
| --- | --- |
| ![Agent configuration](assets/screenshots/AgentConfigScreen.png) | ![Settings](assets/screenshots/SettingsPage.jpeg) |

### Permissions

![Permission screen](assets/screenshots/PermissionScreen.png)

## Project

This repository contains the Flutter mobile application.

## Development

Install the Flutter SDK, then fetch dependencies:

```bash
flutter pub get
```

Run the application:

```bash
flutter run
```

For Flutter setup and platform-specific development guidance, see the [Flutter documentation](https://docs.flutter.dev/).
