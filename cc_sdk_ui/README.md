# CC SDK UI

A comprehensive UI component library for Flutter applications, designed to work seamlessly with `cc_sdk`. This package
is part of the **Hybrid-Shell Super App Architecture**, providing responsive, design-system-aligned widgets.

**Architecture Note**: All widgets are state-management agnostic and follow responsive-first design for the Multi-Screen support in the Hybrid-Shell architecture.

## Features

### UI Components

- **Buttons**: Various button styles including `CcCloseButton`, `CcDebounce`, `CcBaseButton`
- **Dialogs**: Ready-to-use dialogs and bottom sheets
- **Form Elements**: Input fields, text fields, and form validators
- **Loaders & Indicators**: Loading spinners, progress indicators, and skeleton loaders
- **Layout Components**: Flexible containers, cards, and dividers
- **Settings Groups**: `CcSettingsGroup.decoration` accepts a themed `BoxDecoration` for a highlighted
  group; omit it to retain the standard settings surface.
- **Labels**: `CcTicketLabel`, a voucher-shaped label for short titles
- **Text & Typography**: Custom text widgets with consistent styling
- **Animations**: Common animations like fade, scale, and custom transitions

### Key Utilities

- **Widget Extensions**: Helpful extensions for common widget operations
- **Theme Support**: Easy theming and styling utilities
- **Responsive Design**: Components that adapt to different screen sizes
- **Form Handling**: Utilities for form validation and state management

## Installation

Add to your `pubspec.yaml`:

```yaml
dependencies:
  cc_sdk_ui:
    path: libraries/cc_sdk_ui
  cc_sdk:  # Required core functionality
    path: libraries/cc_sdk
```

## Usage

### Basic Button Example

```dart
import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';

CcCloseButton(
  onTap: () {
    // Handle button press
  },
  icon: Icon(Icons.close),
  backgroundColor: context.ccColorScheme.primaryContainer,
)
```

### Text Field with Validation

```dart
import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';

CcTextField(
  controller: _nameController,
  hintText: nameHint, // already translated by the app
  onChanged: (value) {
    // Handle text changes
  },
  validator: (value) => (value ?? '').isEmpty ? requiredMessage : null,
)
```

### Loading Indicator

```dart
import 'package:cc_sdk_ui/export_cc_sdk_ui.dart';

const CcLoadingPage()
```

### Theme Token Usage

Use the color and typography tokens in app theme definitions or custom widgets:

```dart
Text(
  'Welcome',
  style: TextStyle(
    fontSize: CcTypographyParams.titleLarge,
    fontWeight: CcTypographyParams.medium,
    color: CcBaseColors.textPrimary,
  ),
)
```

If you want app-level theme integration, consume `PrjColors` from `modules/theme` and `Theme.of(context).colorScheme` in
widgets instead of hardcoded values.

### Visual styles (themable tokens)

Shape, surface, motion and status colours are `ThemeExtension`s. Register them in each `ThemeData`; a visual style is
just a different set of values. Without them, every widget uses the `standard` value (the SDK's historical look).

```dart
ThemeData(
  extensions: [
    CcShapeTheme.standard.copyWith(radiusLg: 24, cardRadius: 20), // rounder
    CcSurfaceTheme.standard.copyWith(shadowStrength: 0),          // flat
    CcMotionTheme.standard.copyWith(curve: Curves.easeOutBack),   // lively
    const CcStatusColors(),
  ],
)
```

Widgets read them through `CcShapeTheme.of(context)` (or `context.br*`), `CcSurfaceTheme.of(context)` (or
`context.softShadow` / `raisedShadow` / `glowShadow(color)` / `themedShadow(token)`), `CcMotionTheme.of(context)` and
`CcStatusColors.of(context)` (or `context.ccStatusColors`). Never build a `BoxShadow` by hand: a one-off recipe goes
through `context.themedShadow(const CcShadowToken(...))` so a flat style still turns it off. New SDK widgets take colours from `ColorScheme` or these
extensions, never from `CcBaseColors` directly (brand marks and illustrations excepted).

## Dependencies

- `cc_sdk`: Core functionality and utilities
- `flutter_svg`: For SVG image support
- `google_fonts`: For custom typography
- `custom_refresh_indicator`: For pull-to-refresh functionality
- `mask_text_input_formatter`: For input masking
- `shimmer`: For loading placeholders

## Customization

### Theming

You can customize the look and feel by overriding the default theme:

```dart
MaterialApp(
  theme: ThemeData(
    // Your theme overrides
    primarySwatch: Colors.blue,
    // ...
  ),
  // ...
)
```
