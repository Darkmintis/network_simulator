# Example

Demonstrates the Android local-VPN network simulator against JSONPlaceholder.

```bash
flutter run -d android
```

1. Tap the **floating wifi bubble** (drag it if it covers a button).
2. Tap **Start tunnel** and accept the VPN permission. Leave **Normal** selected.
3. Close the panel (or leave it open) and tap **GET /posts**, **GET /posts/1**, or
   **POST /posts**. JSON should appear below the buttons.
4. Switch to **Offline** and retry. Requests time out after **10 seconds**.

Android only. This package does not support iOS.
