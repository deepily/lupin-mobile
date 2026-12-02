---
capability: http-client
pin_algorithm: py3.13.xaad549/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.services.auth.auth_interceptor.AuthInterceptor@b447bb8eb5
  - lupin-mobile:lib.services.network.http_service.requestLogContext@ca7e6c6d9d
  - lupin-mobile:lib.services.network.http_service.HttpService@0f6fe7a6e2
  - lupin-mobile:lib.core.utils.json_fields.asOrNull@44e5e11604
  - lupin-mobile:lib.core.utils.json_fields.fastApiDetail@3ba1d48b93
  - lupin-mobile:lib.core.utils.json_fields.parseDateTime@684ab99e57
  - lupin-mobile:lib.core.utils.json_fields.stringList@948c1778d7
  - lupin-mobile:lib.core.utils.json_fields.nonEmptyString@b7c500a913
---
# HTTP client

One shared `Dio` carries every call to the Lupin FastAPI server. `AuthInterceptor` adds the bearer token and refreshes it on a 401, `HttpService` sets timeouts and debug logging. See [[mobile-auth]] and [[offline-queue]].

## What it does
- `ServiceLocator.registerSharedDio` creates the single `Dio` and keeps its base URL in step with the server context. Repositories take that `Dio` directly. `HttpService` wraps it.
- `HttpService` sets a 10 second connect timeout and 30 second receive and send timeouts. It wraps session id, text-to-speech and health calls.
- It marks the `Dio` as configured, so a second service on the same `Dio` does not add the logging interceptors twice.
- `AuthInterceptor.onRequest` adds `Authorization: Bearer <token>` unless the header exists or the path is `/auth/login`, `/auth/refresh` or `/api/get-session-id`.
- On a 401 the interceptor reads the stored refresh token, refreshes once, updates the access token and replays the request. A multipart body is cloned for the replay.
- If another writer rotated the refresh token first, it retries once with the new stored token. Any other failure calls `onRefreshFailed`, which signs the user out.
- `requestLogContext( path )` gives log metadata with the path and no query string.
- `json_fields` holds the readers that wire models and repositories share. `asOrNull<T>` returns the value when it is a `T`, else null.
- `nonEmptyString` returns a string field, or null when the value is not a string or is empty.
- `stringList` stringifies a list and gives an empty list for anything else. `parseDateTime` returns null for a non-string or unparseable date, so one bad row cannot fail a list.
- `fastApiDetail` returns a FastAPI error body's `detail`, or null when the body is not a map. The detail may be a string, a list or a map.

## Don't
- Don't log a query string. It can carry a token. Use `requestLogContext`.
- Don't replay a multipart request without cloning the `FormData`. The first attempt consumes it.
- Don't refresh on an `/auth/login` or `/auth/refresh` 401, on a request already retried, or while a refresh is running. The interceptor skips all three.
- Don't use `uploadAndTranscribe` for voice replies. It is deprecated, and `AsrService` posts to the synchronous endpoint. See [[asr-dictation]].

## Invariants
- One refresh runs at a time, and one request is retried at most once.
- The interceptor imports no bloc and no credential store. Token read and rotation are callbacks.
