# Design tokens and shared widgets

Source: the design canvas (390x844 mockups). Code: `lib/design.dart` (tokens, `appTheme()`) and `lib/screens/ui.dart` (widgets).
Import `../design.dart` and `ui.dart` in screens. Do not hard-code colors; use `AppColors`.

## Colors (`AppColors`)
| Token | Hex | Use |
|---|---|---|
| primary / primaryDark | #2B4CFF / #1F3BD6 | buttons, active tab, links / active-workout accents |
| primaryTint, primaryBarSoft, primaryBarTrack | #E3E8FF, #D5DCFF, #6B83FF | icon chip, past chart bars, track on blue card |
| ink / inkMuted / inkFaint / placeholder | #0F172A / #475569 / #64748B / #94A3B8 | text, secondary text, chevrons, placeholder + disabled |
| page / card | #EEF0F4 / #FFFFFF | page background / cards |
| border / divider / segmentTrack | #E2E8F0 / #F1F5F9 / #E2E6EE | rules + input border / rows in a card / segmented track |
| destructive (+Tint) | #DC2626 (#FEE2E2) | delete |
| success (+Tint) | #16A34A (#DCFCE7) | done set |
| warning (+Tint, +Ink), sky | #F59E0B (#FEF3C7, #92400E), #0EA5E9 | Fat bar and bars over the Sugar Target, carbs bar |
| superset (+Tint, +Ink) | #8B5CF6 (#EDE9FE, #6D28D9) | stripe and chip of a Superset |
| scrim / shadow | ink at 45 % / 12 % | behind sheets and popups / shadow |
| white / transparent | #FFFFFF / clear | text and icons on a filled or dark area |
| successBright / successDeep / successInk | #4ADE80 / #15803D / #14532D | check on a dark message / text on green |
| primaryInk, primaryDeep, primarySoft, selectedTint | #1E3A8A, #1E40AF, #93C5FD, #DBEAFE | text on a blue tint, link on a dark message, picked item |
| warmUp | #C2410C | mark of a warm-up Set |
| warningDeep, warningDarkInk, warningFaint | #B45309, #78350F, #FFFBEB | warning icon and sugar over the Sugar Target, text and banner |
| destructiveFaint, destructiveLine, destructiveInk | #FEF2F2, #FECACA, #7F1D1D | error banner |
| night, nightPanel | #0B1220, white at 4 % | camera screens |
| panel, handle | #F8FAFC, #CBD5E1 | quiet box, sheet handle and inactive marks |

The shadcn scheme maps: background=page, card=white, primary=blue, secondary=ink (dark button), muted=page, destructive=red, border=input=#E2E8F0, ring=blue.

## Radii (`AppRadius`)
input/button 12, small button 10, card 18, hero card and dialog 22, stat card 16, icon chip 9, sheet top 24.

## Type (`AppText`)
Page title 28/700 (Home 30/800), bar title 18/600, section title 17/700, card title 15/600, body 15/500, small 13, label 13/600 muted, caption 12, button 16/600, input 16.
Big numbers use `AppStat` / `AppText.stat` (tabular digits, 700).
Fonts (SIL Open Font License, in `assets/fonts`): Inter is the theme font. Barlow Condensed (SemiBold, Bold) is used by `AppText.stat` for big numbers.

## Theme (`appTheme()`)
Buttons 52 high, radius 12, 16/600 (ghost 44). Outline button has white fill and #E2E8F0 border. Card: white, radius 18, no shadow. Input: 48 high, white, 1 px #E2E8F0, radius 12. Dialogs: radius 22. Existing `ShadButton`, `ShadInput`, `ShadCard`, `ShadDialog` pick this up.

## Widgets (`lib/screens/ui.dart`)
- `AppPage(title|titleWidget, subtitle, actions, body, fab, footer)`: pushed screen = white 56 px bar with back button and 18/600 title. Tab root (cannot pop) = large 28/700 title on the page color; `subtitle` shows a small line above (Home date). `footer` pins an `AppBottomBar` (Save button).
- `AppBottomBar(child)`: white bar with top rule.
- `AppButton(label, onPressed, kind: primary|dark|outline|destructive|text, icon, small, expand)`: full width, 52 high (small = 44).
- `AppSegmented<T>(value, options: [(v,'Label')], onChanged)`: Sex / Goal toggle.
- `AppUnderlineTabs<T>`: Diary / Stats tabs under a header.
- `AppField(label, controller, unit, placeholder, keyboardType)`: label above a 48 px input, optional unit at the end. For form validation use `ShadInputFormField`; it has the same look through the theme.
- `AppSectionLabel(text)`: small grey heading.
- `AppGroup(children)`: white rounded group with 1 px dividers. Fill with `AppTile`.
- `AppTile(title, subtitle, icon, trailing, onTap, destructive)`: row, 48 high (56 with subtitle). Chevron shows when `onTap` is set. `icon` gives the blue icon chip.
- `AppIconChip(icon, destructive, dark, size)`: 32 px chip (36 dark for workout rows).
- `AppCard(child)`: white card, radius 18. `AppHeroCard(child, onTap)`: blue card, white text.
- `AppStat(value, unit, size)`: big number with small unit. `AppStatCard(label, value, unit, caption, fraction, color)`: Protein / Carbs / Fat style card. `AppProgressBar(fraction, color, track, height)`.
- `showAppSheet(context, builder)`: bottom sheet (scrim, 24 px top radius, grab handle), as in the Workout complete mockup.
- `SheetOptionRow`, used by `showOptionSheet` and `pickOne(..., selected: current)`: 58 px row; the selected one has a check and a `selectedTint` fill to the sheet edges. Leave `selected` out for a sheet of actions.
- `confirmDialog(..., destructive: true)` for red confirm. `showToast`, `pickDate`, `pickTime`, `AppIconButton(color)`, `AppLoading` are unchanged.

## Shell
`AppShell` bottom bar in `lib/main.dart`: 64 high, white, top rule, 22 px icon + 12/600 label, active = blue, inactive = #475569. The in-progress workout bar (`ActiveWorkoutBar`) sits above it; the mockups do not show it, so it keeps the primary-blue strip.

## Not in the mockups
Toast, FAB and the in-progress workout bar have no mockup. They use theme colors only.
