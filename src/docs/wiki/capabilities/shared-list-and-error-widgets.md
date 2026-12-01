---
capability: shared-list-and-error-widgets
pin_algorithm: py3.13.x6a05a1/dart-analyzer-parseString/7.7.1
pins:
  - lupin-mobile:lib.shared.widgets.confirm_sheet.showConfirmSheet@aef90e0292
  - lupin-mobile:lib.shared.widgets.error_notice_banner.ErrorNoticeBanner@058d850e08
  - lupin-mobile:lib.shared.widgets.error_retry_view.ErrorRetryView@2d56457637
  - lupin-mobile:lib.shared.widgets.error_snack_bar.showErrorSnackBar@bc449eea8d
  - lupin-mobile:lib.shared.widgets.nav_card.NavCard@7aa01160fc
  - lupin-mobile:lib.shared.widgets.refreshable_empty_state.RefreshableEmptyState@e83f78e60b
  - lupin-mobile:lib.shared.widgets.section_header_row.SectionHeaderRow@38067c1069
---
# Shared list and error widgets

Small widgets in `shared/widgets` used by several screens. Themes and constants are on [[theme-and-shared-widgets]].

## What it does
- `showConfirmSheet` asks a yes or no in a bottom sheet and returns true only for the confirm button. Decline and dismissal both give false.
- The podcast prompts use `showConfirmSheet`. See [[podcast-from-viewer]].
- `ErrorNoticeBanner` is an error-coloured box whose text is a live region, so a screen reader announces it. The task, holding and broadcast panes use it.
- Focus usually still sits on the pressed button, so nothing else would announce the notice.
- `ErrorRetryView` is a centred message over a Retry button for list screens. `showIcon` adds an error icon and switches the button to the tonal style.
- `showErrorSnackBar` shows a red snackbar on the context's messenger. The artifact and document viewers use it.
- `NavCard` is a tappable card with an icon, title, subtitle and chevron. The home and agentic lists use it.
- `RefreshableEmptyState` puts the empty-list text in a scrollable body, so pull-to-refresh works with no rows.
- `SectionHeaderRow` is the header of a group: an icon, a title and an optional count.

## Don't
- Don't call `showErrorSnackBar` or `showConfirmSheet` on an unmounted context. Callers check `mounted` after any await.
- Don't drop the live region from `ErrorNoticeBanner`. It is what makes the notice audible.

## Invariants
- `showConfirmSheet` never shows a system dialog, only an in-app sheet.
