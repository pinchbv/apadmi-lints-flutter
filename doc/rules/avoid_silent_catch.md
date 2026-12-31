# avoid_silent_catch

Log, rethrow or use a caught error instead of silently ignoring it.

## Details

A `catch` that ignores the error hides bugs. Catching a specific exception is allowed, since that's a deliberate choice, unless the block is empty.

The rule accepts a `catch` that uses the error, rethrows or throws, or logs with `package:logging`.

**BAD:**

```dart
try {
  return jsonDecode(source);
} catch (_) {
  return null;
}
```

**GOOD:**

```dart
try {
  return jsonDecode(source);
} on FormatException {
  return null;
}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      avoid_silent_catch: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/avoid_silent_catch
```
