---
capability: answer-forecast
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.notifications.data.prediction_hint.PredictionHint@4d722cb620
  - lupin-mobile:lib.features.notifications.data.prediction_hint.AlwaysYesRate@027b1eae05
  - lupin-mobile:lib.features.notifications.domain.prediction_seen_tracker.PredictionSeenTracker@19bf741b4f
  - lupin-mobile:lib.features.notifications.presentation.forecast_section.ForecastSection@61ea318a79
---
# Answer forecast

A card that needs an answer carries the server's forecast of that answer in `prediction_hint`. The phone shows it behind a "Show forecast" button that starts closed, as the web clients do. Answers themselves are [[interactive-prompts]]; the cards are in [[notification-inbox]].

## What it does
- `PredictionHint.fromJson` reads the hint. A missing hint reads as `insufficient_evidence`, the same as on the web.
- `headline` gives the forecast answer when the state is `ready`. A yes or no answer is capitalised, with its qualifier after it.
- The other three states show their own text: "Learning, no prediction yet", "Forecast too uncertain to show" and "Forecast unavailable".
- `confidenceLine` reads like "Confidence 87% (cosine similarity)". `alwaysYesLine` reads like "Always yes would be right 52 of 59 times".
- `ForecastSection` sits on focus cards with an open question and on by-date cards with a Respond button.
- `PredictionSeenTracker` sends `POST /api/notify/prediction-seen/{id}` through `NotificationRepository.reportPredictionSeen`. A drawn card with a hint sends `rendered`; the first opening sends `fold_opened`.

## Don't
- Don't let the forecast select an option, fill a draft or submit an answer. It only displays.
- Don't keep the open flag in the widget alone. A card scrolled away and back loses its state, so the tracker remembers it by notification id.
- Don't call the forecast a fold on screen. The button says "Show forecast" and "Hide forecast".

## Invariants
- Each seen report goes once per card. A failed call is forgotten, so the next report retries it.
- A card whose forecast was opened stays open, even when its report failed.
- Conversation-screen cards show no forecast, because their wire model has no `prediction_hint`.
