# Privacy Policy for WebSocket Tester

Effective date: December 12, 2026

This policy covers the WebSocket Tester app for Android and iOS (package `com.hadifahriza.ws_tester`), developed by Hadi Fahriza ("we", "us").

## Summary

WebSocket Tester does not collect, sell or share any personal data. It has no account, no ads, no analytics and no crash reporting. Everything you enter stays on your device, except what you choose to send to the servers you connect to.

## What the app stores on your device

The app keeps the following in its private storage on your device:

- Saved requests: name, URL, query params, headers, message draft and connection settings.
- Which request was open last.
- Your theme choice (System, Light or Dark).

This data is never sent to us. It is deleted when you delete a request in the app, clear the app's data, or uninstall the app.

The data is not encrypted by the app. If you put secrets such as API keys or tokens in a URL or header, they are stored on your device in plain form, protected only by Android/iOS app sandboxing. Avoid saving secrets you would not want kept on the device.

On Android, if you have turned on device backup, the system may include the app's storage in your Google account backup, under Google's own terms. On iOS, it may likewise be included in your iCloud or device backups.

## Network connections

The app connects only to the WebSocket servers whose addresses you enter. When you connect, the app sends that server the URL, params, headers, subprotocols and messages you set up, and receives whatever the server sends back. Those servers are run by you or by third parties, not by us, and their own privacy policies apply to what they do with that data.

TLS certificate verification can be turned off in a request's settings (it is off by default, to allow testing servers with self-signed certificates). With it off, a `wss://` connection is still encrypted but the server's identity is not checked. Turn verification on when connecting to servers you don't control.

The app makes no other network requests.

## Permissions

- **Internet** (Android): needed to open WebSocket connections to the servers you choose.

The app does not request access to your location, contacts, camera, microphone, photos or files.

## Children

The app is a developer tool, not directed at children, and collects no data from anyone.

## Changes to this policy

If this policy changes, the updated version will be posted at this same address with a new effective date.

## Contact

Questions about this policy: CONTACT_EMAIL
