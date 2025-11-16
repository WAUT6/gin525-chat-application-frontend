# gin525 Secure Chat Frontend

Flutter desktop/mobile/web client for the gin525 secure chat backend. It implements login/registration, key decryption, encrypted message viewing, and optional file attachments that are transparently wrapped by the backend before delivery.

## Features
- Login or register users against the Django backend and persist API tokens locally.
- Configure the API base URL directly from the login card (defaults to `http://127.0.0.1:8000/api`).
- List inbox and sent messages with a quick filter. Tapping a message decrypts its AES payload and attachments locally.
- Compose encrypted messages, attach arbitrary files (base64-encoded under the hood), and send them securely.
- Logout and refresh buttons for quickly rotating sessions.

## Project Structure
- `lib/app.dart` – MaterialApp configuration plus splash/auth routing.
- `lib/state/app_state.dart` – Central provider for auth, messaging, crypto, and storage integration.
- `lib/services/` – REST client, auth/chat repositories, PBKDF2/AES/RSA crypto helper, and shared preferences wrapper.
- `lib/screens/` – Authentication and home (messages + composer) screens.
- `lib/widgets/message_card.dart` – Message list UI component plus decrypt bottom sheet.

## Notes
- The client never stores plaintext private keys on disk; they are derived at login and kept in memory until logout.
- Attachments are displayed as base64 in the decrypt sheet so they can be copied back into files manually.
- Extend `AppConfig.defaultApiBaseUrl` if you deploy the backend elsewhere.
