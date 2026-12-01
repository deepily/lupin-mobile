---
capability: local-caches
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.core.storage.storage_manager.StorageManager@5a7241a31f
  - lupin-mobile:lib.core.storage.storage_manager.StorageStats@fb5fbb2244
---
# Local storage

`StorageManager` is the app's key-value and file store. The app has no generic cache layer.

## What it does
- `StorageManager` wraps shared preferences with typed getters and setters, JSON helpers, `removeKeysWithPrefix` and `getStats`. It also appends to files under the documents folder for the log store.

## Don't
- Don't read `StorageManager` before `getInstance()` completes. It is an async singleton.
