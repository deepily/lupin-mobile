---
capability: tts-scenario-script
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:src.scripts.fire-tts-scenarios.Scenario@62f9118ed1
  - lupin-mobile:src.scripts.fire-tts-scenarios.build_scenarios@c2593c6716
  - lupin-mobile:src.scripts.fire-tts-scenarios.load_api_key@6f92516154
  - lupin-mobile:src.scripts.fire-tts-scenarios.fire@37d0c26729
  - lupin-mobile:src.scripts.fire-tts-scenarios.print_scenario_header@2e26d4cbca
  - lupin-mobile:src.scripts.fire-tts-scenarios.summarize@457f860745
  - lupin-mobile:src.scripts.fire-tts-scenarios.main@2806f5f34e
---
# TTS scenario script

`src/scripts/fire-tts-scenarios.py` fires the on-device speech and notification-audio scenarios at a running server. An operator watches the phone between runs. See [[notification-audio-playback]].

## What it does
- `Scenario` is one on-device check, and its `params` are query parameters for `/api/notify`.
- `build_scenarios` returns the ten scenarios from the TODO list, named s1 onward so the command line can pick one.
- `load_api_key` reads the key for the server call. `fire` posts one scenario and returns true on a 200.
- `print_scenario_header` labels each run. `summarize` ends with a table of results.
- `main` runs every scenario or one, with a pause between them and a target email and base URL from the command line.
- It runs from the laptop against the emulator or from the dev server.

## Don't
- Don't point it at a server whose notifications reach real users. Each scenario sends a real notification to the target email.

## Invariants
- Scenarios run one at a time, so the operator can watch the device between them.
