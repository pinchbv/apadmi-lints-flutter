# icon_button_needs_tooltip

Give icon buttons a tooltip or semantic label.

## Details

Without a label, screen readers announce an icon button as just "button". The rule accepts a `tooltip`, a `semanticLabel` on the icon, or a surrounding `Tooltip` or `Semantics` with a label. Test files are ignored.

**BAD:**

```dart
IconButton(icon: const Icon(Icons.close), onPressed: close);
```

**GOOD:**

```dart
IconButton(icon: const Icon(Icons.close), tooltip: t.close, onPressed: close);
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      icon_button_needs_tooltip: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/icon_button_needs_tooltip
```
