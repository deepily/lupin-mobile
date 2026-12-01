---
capability: offline-queue
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.services.network.network_connectivity_service.NetworkConnectivityService@9945d00a15
  - lupin-mobile:lib.services.network.network_connectivity_service.NetworkState@d017df0aae
  - lupin-mobile:lib.services.network.network_connectivity_service.shouldRetryOnNetworkEdge@3be321f976
  - lupin-mobile:lib.services.network.network_connectivity_service.ConnectionQuality@45f3ada920
  - lupin-mobile:lib.services.network.network_connectivity_service.WebSocketConnectionStrategy@032b4c36a4
  - lupin-mobile:lib.services.network.connectivity_refresh.ConnectivityRefresh@a8e129421b
  - lupin-mobile:lib.services.network.connectivity_refresh.fetchErrorLine@4ef49f8ff2
---
# Offline state and connectivity

`NetworkConnectivityService` is the app's one source of connectivity. The app keeps no queue of requests made while offline and has no manual offline switch. See [[http-client]] and [[ws-connection]].

## What it does
- `NetworkConnectivityService` is a singleton. A network interface counts as `connected` only when `GET /health` answers 200 within 5 seconds, otherwise `limited`. After the service closes, a late result is dropped, not emitted.
- It tests latency every 2 minutes and checks connectivity every 30 seconds. `pauseMonitoring` stops both timers while the app is in the background.
- `getConnectionStrategy` maps a `ConnectionQuality` to a `WebSocketConnectionStrategy`: reconnect delay 1 second when excellent, up to 30 seconds when offline or unknown.
- `shouldRetryOnNetworkEdge( previous, next )` is the one rule the task panes use to refetch and retry unsent writes.
- `ConnectivityRefresh` is a bloc mixin for the task list and holding area. The bloc names its `connectivity` service and what `onNetworkRestored` does.
- `startConnectivityRefresh` listens once and judges each change with `shouldRetryOnNetworkEdge`. Only a move to `connected` or `limited` refetches. `close` cancels the subscription.
- `fetchErrorLine` gives a failed board fetch its error line: null for a cancelled request, else the transport message, or `request failed`.

## Don't
- Don't listen to `connectivity_plus` a second time. Read `NetworkConnectivityService`.
- Don't use the app's authenticated client for the health check. It uses a plain client so a sign-in problem cannot read as no network.

## Invariants
- A `connected` to `limited` edge never retries, because the server just stopped answering. A repeat of one state never acts.
- The base URL for `/health` is read on every call, so a server switch takes effect on the next check.
- A request that cannot be sent fails to its caller. Nothing stores it for a later send.
