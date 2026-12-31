# no_trailing_comments

Put comments on their own line, above the code.

## Details

Trailing comments make lines long and are easy to miss. Comments for tools, such as `// ignore:` and `// coverage:ignore-line`, are allowed.

**BAD:**

```dart
const timeout = 15; // In seconds
```

**GOOD:**

```dart
// In seconds
const timeout = 15;
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      no_trailing_comments: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/no_trailing_comments
```
