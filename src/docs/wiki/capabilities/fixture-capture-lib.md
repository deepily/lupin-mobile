---
capability: fixture-capture-lib
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:src.scripts._fixture_lib.project_root@71c6f43571
  - lupin-mobile:src.scripts._fixture_lib.fixtures_dir@fc105502a4
  - lupin-mobile:src.scripts._fixture_lib.post_json@6be126473f
  - lupin-mobile:src.scripts._fixture_lib.get_json@85b28c1c67
  - lupin-mobile:src.scripts._fixture_lib.redact_tokens@288652c9c3
  - lupin-mobile:src.scripts._fixture_lib.redact_timestamp_fields@d53b4d2702
  - lupin-mobile:src.scripts._fixture_lib.contains_jwt@4e9941922c
  - lupin-mobile:src.scripts._fixture_lib.assert_no_jwt_residue@db96152ac9
  - lupin-mobile:src.scripts._fixture_lib.write_fixture@035a655fb7
  - lupin-mobile:src.scripts._fixture_lib.login_for_capture@bb521bc1cb
  - lupin-mobile:src.scripts._fixture_lib.build_query@d8eed5504b
---
# Fixture capture library

`src/scripts/_fixture_lib.py` is the shared base of the capture scripts. It uses only urllib. The fixtures it writes live under `test/fixtures/<domain>/`, see [[test-keys-and-fixtures]].

## What it does
- `post_json` and `get_json` return the status and the decoded body. Error bodies come back too, so a refusal can be captured.
- `login_for_capture` logs in and returns the raw body, the access token and the refresh token.
- `build_query` builds `path?k=v` with every value percent-encoded.
- `redact_tokens` swaps each JWT for a stable placeholder and exits with code 3 when it cannot.
- `redact_timestamp_fields` normalizes non-null timestamps in place.
- `contains_jwt` finds a token anywhere in a body, and `assert_no_jwt_residue` fails when one survived redaction.
- `write_fixture` writes JSON with a stable key order, so a re-capture produces a clean diff.
- `project_root` finds the repo root from the file's own location, and `fixtures_dir` returns the domain folder, created on demand.

## Don't
- Don't add a `websockets` import here. Six scripts import this module, and each would break on a machine without the package.
- Don't write a fixture before the token check passes.

## Invariants
- Every fixture is real server output with identity and tokens redacted. A hand-written one encodes the author's assumptions about nullability.
