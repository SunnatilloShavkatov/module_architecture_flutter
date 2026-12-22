---
name: service
description: Write a long-lived client such as a websocket, audio player, realtime stream or push listener. Use when code keeps a connection, subscription or timer open.
---

- A service is not a usecase: no `Either`, no `Failure`, no `BuildContext`, no messages to the user.
- External I/O: `abstract interface class ChatService` + `final class ChatServiceImpl` in one file, `lib/src/data/service/`, registered in DI.
- Pure logic (parser, tracker): plain `class` in `lib/src/service/`, no DI.
- Mutable fields (socket, subscription, timer) are allowed here.
- Inject the external client so it can be tested: `typedef SocketFactory = WebSocketChannel Function(Uri uri);`.
- Errors: `logMessage('...', error: e, stackTrace: s)` and a value on the stream. Never log the token or message body.
- Connect with `wss://` only. Never accept an invalid certificate.

## Ownership

The page mixin owns the service, starts it and closes it in `_disposeMixin()`. Data flow:
service stream → mixin → `bloc.add(...)` → state → mixin.
Whatever is opened has a `dispose()` or `disconnect()`, and it is always called.
