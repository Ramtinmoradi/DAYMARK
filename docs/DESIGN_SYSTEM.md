# DAYMARK — Design System Implementation

## Colors (`lib/core/design_system/theme/app_colors.dart`)

| Token | Hex | Usage |
| :--- | :--- | :--- |
| `primaryNavy` | `#24364B` | Primary actions, active nav tab, checkboxes, progress fill |
| `deepNavy` | `#172638` | Headings, hero productivity card background |
| `mutedBlue` | `#DCE5EF` | Secondary buttons, progress tracks, today highlight |
| `background` | `#F5F7FA` | Scaffold canvas and nested input fills |
| `surface` | `#FFFFFF` | Cards, bottom nav, modals, icon buttons |
| `mainText` | `#202B38` | Primary body text and task titles |
| `secondaryText` | `#788596` | Decorative muted icons |
| `onSurfaceVariant` | `#535F6F` | WCAG AA secondary text and metadata |
| `border` | `#E5EAF0` | 1px hairline borders |
| `accentOrange` | `#D99155` | High-priority flag, calendar urgent dot, hero progress fill |
| `softOrangeBg` | `#F8EBDD` | High-priority badge background |
| `onSoftOrange` | `#6E3902` | High-priority badge text & urgent timestamps |
| `success` / `successBg` | `#1F7A53` / `#E6F4EE` | Completed badges & banners |
| `error` / `errorBg` | `#BA1A1A` / `#FFEDEA` | Destructive buttons, overdue badges, error banners |

## Typography (`lib/core/design_system/theme/app_typography.dart`)

- **Mulish**: `displayLg` (34), `displayLgMobile` (28), `headlineLg` (24), `headlineMd` (20), `titleLg` (17).
- **Instrument Sans**: `titleMd` (15), `bodyLg` (15), `bodyMd` (14), `bodySm` (12), `labelLg` (14), `labelMd` (12), `labelSm` (12).
- **Source Code Pro**: `monoSm` (12) with `FontFeature.tabularFigures()`.

## Spacing, Radius, Dimensions & Motion

- **Spacing** (`AppSpacing`): `xs=4`, `sm=8`, `md=12`, `lg=16`, `xl=20`, `xxl=24`, `xxxl=32`.
- **Radius** (`AppRadius`): `sm=8`, `defaultRadius=12`, `md=14`, `lg=16`, `xl=20`, `full=9999`.
- **Motion** (`AppMotion`): `stateChange=120ms`, `surfaceEnter=220ms`, `surfaceExit=160ms`.

## Theme Integration

`AppTheme.lightTheme` configures Material 3 `ColorScheme`, `TextTheme`, `CardTheme`, and attaches `DaymarkColors` and `DaymarkTypography` `ThemeExtension`s accessible via `context.daymarkColors` and `context.daymarkTypography`.

## Core & Feature Components

- **Core**: `AppButton`, `AppIconButton`, `AppTextField`, `AppDropdown`, `AppPickerTile`, `AppFilterChip`, `PriorityBadge`, `StatusBadge`, `TaskCheckbox`, `ProjectProgress`, `AppConfirmDialog`, `AppEmptyState`, `StorageErrorBanner`.
- **Feature**: `TaskCard`, `SubtaskChecklistItem`, `TaskMetadataGrid`, `EditTaskSheet`, `ProjectCard`, `ProjectStatsRow`, `ProjectFormSheet`, `ProjectDetailsSheet`, `CalendarHeader`, `CalendarDayCell`, `CalendarMonthGrid`, `ProductivitySummaryCard`, `UpcomingDeadlineTile`, `AppFab`, `NotificationsPopover`.
