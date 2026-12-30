# Changelog

## Unreleased

- `CcSettingsGroup.decoration` supports a caller-provided themed surface, including gradients and shadows.
- `CcSocialLoginButton` centers its icon and shrink-wrapped label together, keeps side padding on narrow
  buttons, and scales the Google artwork to its responsive canvas size.
- `CcSocialLoginButton` constrains long labels to the available button width on narrow layouts.
- `CcListBannerSmall` grows to fit wrapped descriptions and larger text.
- `CcCategoryGroupItem.iconBuilder` (passed through `CcCategoryGroupSection` to `CcCategoryChip`): draws the
  chip's icon in place of the one `iconCode` names, for a style that has artwork of its own.
- `CcSettingsTile`: a short trailing value sits right beside the chevron (it was left-aligned in a 120 dp box).
- `CcGlassNavigationController.revealHold` defaults to 3 seconds (was 2); the selected item's label of
  `CcGlassNavigationBar` carries a soft 30% shadow.
- `CcSideSafeArea.hasBottomPadding`: with `padVertical`, false leaves the bottom unpadded, for a page that runs
  under a floating bar.
- `CcTextField` with `maxLines` above 1 starts one line high and grows with its text (the height is its
  minimum), instead of clipping the wrapped lines.
- `CcSubmitButton.leading`: a widget of the caller's own in place of `leadingIcon`; the icon sits on a soft shadow
  so it does not melt into the button's fill.
- `CcPackIcon` hands a white glyph (one on a coloured fill) to the pack as well,
  which decides how to draw it there, and every widget of the package draws
  its icons, controls included, with `CcPackIcon`, so a style can redraw all
  of them. `CcHeroBannerCard`'s value icon follows the pack.
- `CcPackCheckbox`: a Material `Checkbox` that a pack redraws (its check box
  artwork, same box and tap target); `CcCheckBox` follows the pack the same way.

- `CcSettingsTile` keeps its value and its chevron clear of the label and of
  each other (a style's artwork fills its icon box, where a glyph left air),
  and wraps a long label to a second line instead of cutting it.
  `CcSettingsGroup` does the same for its badge and chevron.

- The same room between an icon and its text in the banners, chips, section
  header, date picker, name field and submit button. `CcSettingsTile` gives its
  texts all the width left of the value and chevron, which sit on the right
  edge. The glass bar's selected destination has no tint by default
  (`selectedBackgroundColor` adds one) and a bold label as wide as its text.

### Added

- `CcGlassSurface`: a frosted panel — the content behind it blurred, a gradient
  fill, a lit rim painted along its edge and a hairline outside it, so it reads
  as glass on a light page as well as a dark one.
- `CcGlassNavigationBar` + `CcGlassNavigationController`: a floating frosted
  pill that collapses to the selected destination and opens on a tap, on a
  swipe up, or for a moment when the app announces it (`reveal`); a swipe down
  takes it off screen. Its destinations are the same `CcCurvedNavigationItem`,
  and each has exactly two looks. `CcAdaptiveNavigationScaffold` builds it from
  `style: CcNavigationBarStyle.glass` (the default stays the curved bar), lets
  the page run under it (`Scaffold.extendBody`) and brings it back when the
  page is scrolled towards its top.
- `CcIconPack` (`ThemeExtension`) and `CcPackIcon`: a visual style can draw its
  own artwork for Material glyphs, in the same box as the glyph. `CcIconToken`,
  `CcSheetHeader`, `CcBaseDialog`, `CcListBannerMedium`, `CcLockOverlay`, the
  empty and error pages and `CcSpeechBubbleIcon` read it. No visual change
  when the app registers no pack.
- Themable design tokens, so an app can offer several visual styles: four
  `ThemeExtension`s, each with a `standard` value equal to what the SDK used
  before (no visual change when the app registers none) and an `of(context)`
  that falls back to it.
  - `CcShapeTheme`: corner radii. `CcBorderRadius` / `context.br*` and
    `CcWidgetHelper.getBorderRoundedLG` read it.
  - `CcSurfaceTheme`: shadows and border widths. Three named shadow recipes
    (`softShadow`, `raisedShadow`, `glowShadow`, each a `CcShadowToken` of
    opacity, blur, offset and spread) and a `shadowStrength` that multiplies
    the opacity of every shadow (0 = flat style, `hasShadows` false). Read
    through `context.softShadow`, `context.raisedShadow`,
    `context.glowShadow(color)` and `context.themedShadow(token, color:)`
    for one-off recipes. Every SDK widget shadow goes through it, as do
    `CcWidgetHelper.getBoxShadows` (card shadow colour, blur, offset),
    `CcCard` and `context.borderSubtle/Medium/Strong`.
  - `CcMotionTheme`: `short` / `medium` / `long` durations and the expand
    `curve`. `CcOptionTile`, `CcCalendarMonthGrid`, `CcQuickDateRow`,
    `CcYearGrid`, `CcSettingsGroup` and `CcFadeWidget` read it.
  - `CcStatusColors`: success, warning, error, info. `CcBaseDialog`,
    `CcPullToRefreshMixin`, `CcLoadMoreList` and the curved navigation badge
    read it. `context.ccStatusColors` reads it too.

- `CcTwoColumn` splits evenly along a vertical fold or hinge
  (`MediaQuery.displayFeatures`) and puts the crease in the gap;
  `CcTwoColumn.verticalFoldOf`.
- `CcSideSafeArea`: keeps a foreground clear of side insets (a flip phone's
  cover cutout, a landscape notch). `CcGradientAppBar` now does it too.
- `CcReferenceWindow.padding` (system insets) and
  `CcReferenceWindows.flipCover` / `sideInsets`; `foldInner` has its bars.
- `CcSheetCard`, the floating washed surface of every sheet, and
  `CcSheetTheme`, its highlight colours set once in the app theme.
  `showMessageBottomSheet` and `CcBodyShowMessage` take an `icon`.
- `CcSpotlightSheetFrame`: a floating bottom sheet with a colour wash, faint
  dots (`CcDotFadePainter`) and a raised icon, described by
  `CcSheetSpotlight`. `CcWheelSheetFrame`, `CcWeekdayPickerSheet` and
  `CcYearWheelSheet` take a `spotlight`; `CcHorizontalWheel` takes a `selectedColor`.
- `CcBaseColors.orange400` and `orange700`.
- `CcSettingsGroup`: optional header (`title`, `titleBadge`) and collapsing
  rows (`collapsed`, `onToggle`); the owner keeps the state.
- `CcHorizontalWheel`: a horizontal row whose centred choice is selected
  (three in view, faded sides, free fling that rests on a whole choice;
  long labels shrink together, so neighbours never touch), with its
  `CcItemSnapPhysics`.
- `CcYearWheelSheet` and `CcDateWheelSheet` (month, day, year) built on it,
  with their shared `CcWheelSheetFrame`.
- `CcTicketLabel`: a small voucher-shaped label for a short title (scalloped
  sides, two perforation lines with notches, soft shadow) with a configurable
  `backgroundColor` and `foregroundColor`.

### Fixed

- `CcQuickDateRow`: the label took the whole width, so the buttons always sat
  on a second line. Label and buttons now share one line, and wrap only where
  they do not fit.
- `CcPickerSheetFrame`: action buttons that do not fit side by side (long
  labels, large text) now stack instead of overflowing.
- `CcBodyShowMessage` (used by `CcDialogHelper.showMessageBottomSheet`): the
  Cancel button was white text on `outline`, unreadable where `outline` is
  light (e.g. dark themes). It now uses `surfaceContainerHighest` /
  `onSurface`, and its default label comes from `MaterialLocalizations`
  instead of the English `'Cancel'`.

### Breaking (next release: 3.0.0)

- `CcWidgetHelper.getBorderRoundedLG()` takes a `BuildContext`, to read
  `CcShapeTheme.cardRadius`. Migration: `getBorderRoundedLG(context)`.
- Widget shadows go through `CcSurfaceTheme`, so they scale with the window
  (`respDim`) everywhere: `CcEditBadge` and `CcFloatingActionButton`
  (`elevation`), which used fixed sizes, grow slightly on tablets.
  `CcWidgetHelper.getBoxShadows` returns no shadow when `shadowStrength` is 0.
- Widget defaults come from the theme instead of fixed `CcBaseColors`
  (identical for an app whose scheme uses the same colours): navigation bar,
  rail and adaptive scaffold (active `primary` instead of `brand500`, active
  icon `onPrimary`, inactive `onSurface` at 50 %, light background
  `surface`), `CcFloatingActionButton` (`backgroundColor` / `foregroundColor`
  are nullable; defaults `onSurface` at 70 % / `surface`), `CcTextField`
  (fill `surface`, border `onSurface` at 50 %), `CcCountDown` (`onSurface`;
  it was black, unreadable on dark themes), `CcAppNameWidget` (`onSurface` at
  40 %), `CcLoadMoreList` text (`onSurfaceVariant`), `CcBodyShowMessage`
  confirm text (`onPrimary`), the card shadow's under-layer (`surface`).
  Migration: pass the colour explicitly to keep a different one. Still fixed
  on purpose: social sign-in brand colours, icon illustration palettes, and
  the contrast ink of `CcTicketLabel`.
- `CcCustomRefreshIndicatorState` is private: one public type per file, and
  nothing used it. Migration: use `CcCustomRefreshIndicator` only.
- Removed `CcCurvedNavigationMixin`. It built the bottom bar and the rail
  from one item list, and shipped hard-coded English defaults (`'Dashboard'`,
  `'Notification'`, `'Profile'` and a default item list). Migration: use
  `CcAdaptiveNavigationScaffold(destinations: ..., currentIndex: ...,
  onSelect: ..., body: ...)`, which also picks bar or rail by window size and
  keeps the page's state; build the bar or rail alone with
  `CcCurvedNavigationBar` / `CcNavigationRail`.
- `buildDomainGradientAppBar(context, ...)` is now
  `CcGradientAppBar.create(context, ...)` (file `cc_gradient_app_bar.dart`),
  same parameters and look: the old name carried a domain word and was a
  top-level function. Migration: rename the call.
- Methods that answer yes/no use the `has` prefix too: `isAtLeast` / `isBelow` (window size classes) -> `hasAtLeast` / `hasBelow`, `isSmallTablet` -> `hasSmallTablet`, `isScrollingToEnd` / `isScrollingClickStart` / `isScrollingClickEnd` -> `has...`.
  Migration: rename the calls.
- Booleans use the `has` prefix instead of `is` (root `AGENTS.md`
  rule 12): `isLoading` -> `hasLoading`, `isVisible` -> `hasVisible`, `isDark` -> `hasDark`, `isCurved` -> `hasCurved`, and every other `isX`. Migration: rename the references (same behaviour).
- Abbreviations are spelled out: `bgColor` -> `backgroundColor`,
  `defaultBgColor` -> `defaultBackgroundColor`, `isCancelBtnShown` ->
  `hasCancelButtonShown`, `isActionBtnVisible` -> `hasActionButtonVisible`.
  Migration: rename the named arguments.
- Every public widget carries the `Cc` prefix and no abbreviation:
  `CcErrorPage`, `CcLoadingPage`, `CcEmptyPage`, `CcFadeWidget`,
  `CcFadePageWrapper`, `CcHorizontalFadeScrollView`, `CcAppNameWidget`,
  `CcSocialLoginType`, `CcCurvedBarView`, `CcCurvedBubble`, `CcCurvedBadge`,
  `CcCurvedNavigationTile` (was `CurvedNavTile`), `CcCurvedNotchPainter`;
  `BgGradientWidget` is `CcGradientBackground`; the `*Btn` buttons are
  `*Button` (`CcBaseButton`, `CcBackButton`, `CcCancelButton`,
  `CcClearButton`, `CcCloseButton`, `CcCopyButton`, `CcNextButton`,
  `CcSocialLoginButton`, `CcActionButtonInDialog`). Migration: rename the
  references (same API).
- Renamed `CcPullRefreshMixin` to `CcPullToRefreshMixin` and
  `CcInteractBtnWrapper` to `CcInteractionWrapper`, so each class matches its
  file name. Migration: rename the references (same API).
- No longer depends on `cc_sdk` and no longer re-exports
  `package:cc_sdk/export_cc_sdk.dart`, so the design system pulls no device,
  network or storage plugin. Migration: files that use `.Log()`, `getIt`,
  helpers or capability interfaces import `package:cc_sdk/export_cc_sdk.dart`
  as well.
- `CcScale` and `CcWindowSizeClass` / `CcWindowHeightClass` moved here from
  `cc_sdk` (same API, exported from this barrel).
- Removed `CcRewardCompletionBanner` and `CcGuidelineBadge` (a showcase banner
  and an app's onboarding badge). Migration: keep a copy in the app.
- Errors caught by `CcWidgetHelper.markNeedsBuild` and the confirmation dialog
  of `CcDialogHelper` go to `FlutterError.reportError` instead of `.Log()`.
- Widget-building mixins moved here from `cc_mixin`: `CcViewConfigMixin`,
  `CcPullToRefreshMixin`, `CcLoadMoreMixin`, `CcCurvedNavigationMixin`.
  Migration: import them from `package:cc_sdk_ui/export_cc_sdk_ui.dart`.
- `showDoubleBackPressSnackBar` moved here from `cc_mixin`; use it from
  `DoubleBackToExitMixin.showBackPressHint`.
- No longer depends on `loadmore`. `CcLoadMoreMixin.buildLoadMore` now takes
  `itemCount` + `itemBuilder` (plus optional `labels`, `controller`,
  `padding`, `physics`) instead of a `child` list, and builds the new
  `CcLoadMoreList`. `CcLoadMoreItem` is removed. Migration: pass the item
  count and builder of the former `ListView.builder`.
- No longer depends on `curved_navigation_bar_pro`: the bar is adapted into
  `lib/src/widgets/navigation/curved/` (MIT notice kept), same look. Removed
  `CcCurvedNavigationBar.navbarStyle` and
  `CcCurvedNavigationMixin.navbarStyle` (a `dynamic` preset nobody set).
  Migration: set the colors and sizes directly.
- `CcCurvedNavigationItem` moved to its own file (same barrel, no change for
  callers).

### Added

- `CcPickerSheetFrame.onCancel`: lets the first button return a result of its
  own instead of only closing the sheet.
- `CcOptionTile`: one choice in a picker list (leading mark in a tinted
  circle, optional overline, title, optional trailing value, selected state) on
  a glassy rounded tile.
- `CcLockOverlay`: dims a locked child, blocks touches on it and covers it
  with a lock badge; an optional `onLockedTap` explains how to unlock.
- `CcAdaptiveBottomSheet.show` (modal sheet narrowed and centred from a small
  tablet up) and `CcAdaptiveBottomSheet.constraintsFor`.
- `CcTwoColumnPair`: one or two cards side by side on a landscape tablet,
  stacked elsewhere.
- `CcShimmerList`: horizontal row of shimmering tiles for loading pickers.
- `CcScrollReveal.reveal`: centres an item of a horizontal row.
- `CcGradientBackground.page(child:)`: a page body over a faint, even tint.
- Form building blocks: `CcNumericKeypad` (3 × 4 number pad, optional `000`
  key), `CcKeypadPanel` (keypad + quick picks + clear / copy / done, texts in
  `CcKeypadLabels`), `CcQuickValueChips` / `CcQuickValue` (formatted quick-pick
  chips), `CcFormCard`, `CcFormTwoColumn` (landscape-tablet entry form),
  `CcSubmitButton` (spinner, badge, gradient).
- Dates: `CcQuickDateRow` (today / yesterday / calendar), `CcDatePickerSheet`
  with `CcCalendarMonthGrid` and `CcYearGrid`. Month, weekday and button texts
  come from `MaterialLocalizations`; the first weekday follows the locale
  unless `firstDayOfWeekIndex` is given.
- Lists and stats: `CcEditableListItem` (glassy card with edit / delete /
  drag badges in edit mode), `CcStatRow` (`label: value`), `CcSettingsTile` +
  `CcSettingsGroup`, `CcSheetHeader` (gradient top of a bottom sheet),
  `CcProgressPie`, `CcRatingPill` (tappable stars, label from the caller).
- `CcPickerSheetFrame`: the shared frame of picker / info bottom sheets
  (header, tinted body, optional Cancel / OK row with Material labels).
  `CcDatePickerSheet` now uses it. `CcSheetHeader` gained `icon` and
  `titleMaxLines`. `hasScrollableBody` caps the sheet at 90 %
  of the window and lets a self-scrolling body fill the rest.
- Simple pickers on the frame: `CcYearPickerSheet`, `CcWeekdayPickerSheet`
  (names passed in, Monday first) and `CcTextInputSheet` (one line of text).
  `CcYearGrid` gained `columns`, opens scrolled to the selected year and is
  capped at 40 % of the window height.
- `CcConfirmSheet` + `CcConfirmTone`: centred confirmation sheet (round
  icon, title, optional highlight, message, optional extra widget, Cancel and
  a destructive or primary confirm button). `show` returns `true` when
  confirmed. `messageMaxLines` (default 6) for longer messages.
- `CcAdaptiveNavigationScaffold`: the app shell's navigation by window size —
  `CcCurvedNavigationBar` at the bottom below the expanded class,
  `CcNavigationRail` beside the content from it (labels from extraLarge); the
  page keeps its state across the switch, sits in `CcNavigationRailScope`,
  and the bar caps a gesture indicator's inset. `navigationBuilder` lets the
  app add its own reactive rebuild.
- `CcReferenceWindows` / `CcReferenceWindow`: the shared window sizes to test
  adaptive layouts on (phones, foldables, Android 7"/10", iPad mini / 11" /
  13", iPad Split View, landscape, desktop).
- `CcLoadMoreList` and `CcLoadMoreLabels` (translated footer texts).
- `environment.flutter` constraint, like the other SDK packages.

### Added

- Added `example/main.dart` and tests; `test/example_test.dart` keeps the example working.

### Changed

- Every sheet frame (`CcPickerSheetFrame`, `CcWheelSheetFrame`,
  `CcConfirmSheet`, `CcBodyShowMessage`) is a `CcSheetCard`.
  `CcSheetHeader` is no longer a primary gradient bar: it draws a highlighted
  icon and texts on the surface (new `compact`, `accent`). Custom
  `headerTrailing` widgets must use on-surface colours.
- `CcWeekdayPickerSheet` picks on a `CcHorizontalWheel` instead of a grid:
  one confirm button (new `confirmLabel`), dismissing cancels.
- `CcTwoColumn.shouldUse` (and so `CcTwoColumnPair`, `CcFormTwoColumn`) now
  requires the window's shortest side to be at least 600 dp, not only its
  width: a phone held sideways (e.g. 844×390) keeps one column even in an app
  that does not lock phones to portrait. Tablets and unfolded foldables are
  unchanged. `CcWindowSizeClass` docs now say that 10–11" tablets held upright
  are a medium window.
- `CcDialogHelper.showModalBottomSheet` and `showMessageBottomSheet` now use
  `CcAdaptiveBottomSheet`: from a small tablet up the sheet is 480 dp wide and
  centred instead of Material's 640 dp. Phones are unchanged.
- No longer depends on the `get` package. `CcKeyboardHelper` without a
  `BuildContext` now uses `FocusManager` (`showKeyboard` focuses in the root
  focus scope, `hideKeyboard` unfocuses the primary focus) instead of
  `Get.context` / `Get.focusScope`. Apps that use GetX declare `get`
  themselves.

### Breaking

- Removed `CcWidgetHelper.getBoxFitType` (guessed the device model from width
  and bottom padding), without a deprecation release: nothing in this
  workspace called it. Migration: choose the `BoxFit` from the space given
  (`LayoutBuilder` / `CcWindowSizeClass`).

## 2.0.0

- Version aligned with the rest of the SDK (was 1.0.0). No API change.
