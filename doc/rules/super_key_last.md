# super_key_last

Put `super.key` after the widget's own constructor parameters.

## Details

The parameters that matter to the reader come first. Works well together with [always_put_required_named_parameters_first](https://dart.dev/tools/linter-rules/always_put_required_named_parameters_first).

**BAD:**

```dart
const Title({super.key, required this.text});
```

**GOOD:**

```dart
const Title({required this.text, super.key});
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      super_key_last: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/super_key_last
```
