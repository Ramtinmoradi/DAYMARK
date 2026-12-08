# DAYMARK — Design System Implementation

## Colors, Typography & Tokens
(Preserved from DAYMARK Design System: `#24364B` Primary Navy, `#172638` Deep Navy, `#DCE5EF` Muted Blue, `#F5F7FA` Background, `#FFFFFF` Surface, `#D99155` Accent Orange, `#1F7A53` Success, `#BA1A1A` Error.)

## RTL / LTR Directionality
- `MaterialApp.router` automatically switches `Directionality` between `TextDirection.ltr` (`en`) and `TextDirection.rtl` (`fa`).
- Direction-sensitive layouts use `EdgeInsetsDirectional`, `AlignmentDirectional` (`ProjectProgress`), `PositionedDirectional` (`NotificationsPopover`), and direction-aware navigation chevrons (`CalendarHeader`, `Icons.arrow_back_rounded`).
- Offline-safe typography falls back cleanly to system Persian and Latin fonts when custom `.ttf` files are not bundled in `assets/fonts/`.
