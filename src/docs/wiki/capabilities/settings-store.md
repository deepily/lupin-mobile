---
capability: settings-store
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.core.settings.settings_manager.SettingsCategory@f9e6903e7a
  - lupin-mobile:lib.core.settings.settings_manager.SettingType@83b4a98eca
  - lupin-mobile:lib.core.settings.settings_manager.SettingDefinition@eaf83f0ecd
  - lupin-mobile:lib.core.settings.settings_manager.SettingsManager@75952cfa44
  - lupin-mobile:lib.core.settings.settings_manager.SettingsChangedEvent@8d01d65c95
---
# Settings store

`SettingsManager` holds every user preference as a typed `SettingDefinition`, persists it through `StorageManager`, and announces changes. Storage is in [[local-caches]].

## What it does
- `SettingsManager` is an async singleton built with `getInstance()` and registered by [[app-bootstrap-and-di]]. Keys are dotted, such as `voice.enabled`, and are stored under `settings.<key>`.
- A definition carries a default, an optional range, an optional `allowedValues` list, an optional `validator`, `requiresRestart` and `isAdvanced`. `isValid` checks the range, the list and the validator.
- On start, `SettingsManager` loads every stored value and resets any invalid one to its default.
- `setSetting` validates, updates the cache, persists, then emits a `SettingsChangedEvent` on the `onSettingsChanged` stream. A persistence failure restores the old cached value and rethrows.
- `exportSettings` leaves out advanced settings. `importSettings` skips unknown keys and logs any value that fails validation.

## Don't
- Don't call `getSetting` with a key that has no definition. It throws `ArgumentError`, and `setSetting` does the same.
- Don't add a setting without a `SettingDefinition` in `_registerDefaultSettings`. A key outside that list can be neither read nor written.
- Don't expect `exportSettings` to round-trip advanced settings. They are never exported.

## Invariants
- A stored value that fails its definition never reaches a reader. It is replaced by the default at start.
- An invalid value passed to `setSetting` throws `ValidationError.invalid` and changes nothing.
- The event carries `requiresRestart`, but `hasChangesRequiringRestart` is a placeholder that always returns false.
- Outside the locator and the settings files, no file in `lib/` refers to the class today.
