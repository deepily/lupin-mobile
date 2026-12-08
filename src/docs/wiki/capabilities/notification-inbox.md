---
capability: notification-inbox
pin_algorithm: py3.13.xd4331a/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.features.notifications.data.notification_models.NotificationItem@a448d6731d
  - lupin-mobile:lib.features.notifications.data.notification_models.ConversationMessage@b9e58f2cdc
  - lupin-mobile:lib.features.notifications.data.notification_models.SenderSummary@aabb443f77
  - lupin-mobile:lib.features.notifications.data.notification_repository.NotificationRepository@21a70b077f
  - lupin-mobile:lib.features.notifications.data.notification_repository.NotificationApiException@d862b3eab6
  - lupin-mobile:lib.features.notifications.domain.notification_bloc.NotificationBloc@dae4556894
  - lupin-mobile:lib.features.notifications.presentation.inbox_screen.InboxScreen@c1b75acb05
  - lupin-mobile:lib.features.notifications.presentation.conversation_screen.ConversationScreen@e4ceb036c8
  - lupin-mobile:lib.features.notifications.presentation.message_stamp.MessageStamp@2c4e251136
  - lupin-mobile:lib.features.notifications.data.voice_persona.VoicePersona@8a2774f856
  - lupin-mobile:lib.features.notifications.presentation.persona_badge.PersonaBadge@410907e6e4
  - lupin-mobile:lib.features.notifications.data.ask_resolution.AskResolution@0c773b28d4
  - lupin-mobile:lib.features.notifications.domain.notification_state.PersonaSnapshotMixin@5712b8cd77
  - lupin-mobile:lib.features.notifications.presentation.notification_card_body.NotificationCardBody@d57b6b7287
  - lupin-mobile:lib.features.notifications.presentation.notification_card_body.TintedStatusChip@4ac97f61fb
---
# Notification inbox

The inbox lists the senders who notified the user, opens one sender's conversation and stays fresh from WebSocket frames. Card answers are [[interactive-prompts]]; badges are [[voice-personas]]. The server half is lupin's `notification-delivery` page. Detail pages: [[notification-wire-models]], [[notification-bloc-events]], [[notification-bloc-states]].

## What it does
- `NotificationRepository` wraps the `/api/notifications/...` routes on the shared Dio. Every failure becomes `NotificationApiException` with the server's `detail` text. Most path segments are percent-encoded; `markPlayed` and `deleteOne` put the notification id in raw.
- `NotificationBloc` loads four views: the sender list, one flat conversation, a sender's dates and a conversation grouped by date. Each emits `NotificationsLoading`, then a loaded state or `NotificationsError`.
- `NotificationsExternalUpdate` is the WebSocket path. It routes by type, then refetches the current view. A failed refresh keeps the last good state.
- Ordinary types pass the foreground delivery gate and ding through `NotificationAudioService.handleIncoming`; see [[notification-audio-playback]]. The three commons types do nothing here.
- `InboxScreen` shows one tile per sender. Swiping a tile deletes that sender's conversation with no confirmation. A long press offers mute; see [[notification-filtering]].
- `ConversationScreen` shows messages newest first, hides stop-list matches behind a chip and collapses a progress group into one card. An open question never collapses.
- `NotificationCardBody` is the shared middle of a card: title, message, abstract and Respond button. The conversation, by-date and focus cards use it, and the focus bubble sets its own gaps. `TintedStatusChip` is the tinted priority or state chip. `MessageStamp` draws the local `HH:mm:ss` stamp, with an `MM-dd` prefix for another day.

## Don't
- Don't look for a second `NotificationItem` under `shared/models`. The only one is in `notification_models.dart`.
- Don't pass a TTS orchestrator to `NotificationBloc`. `FocusChatBloc` is the only speaker; a second one would speak every frame twice.
- Don't expect a screen to call `deleteOne`, `deleteDate`, `activeConversation` or `projectSessions`. Nothing calls them.

## Invariants
- A refresh before any view has loaded does nothing. Each model's `fromJson` fills defaults and does not throw.
