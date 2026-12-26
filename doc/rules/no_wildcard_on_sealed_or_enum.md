# no_wildcard_on_sealed_or_enum

List every case when switching over your own enums and sealed classes.

## Details

With a `_` or `default` case, the compiler can't tell you which switches to update when you add a new case. The rule only checks types declared in the same package, because types from other packages can get new cases in an update.

**BAD:**

```dart
final label = switch (state) {
  Loaded(:final title) => title,
  _ => 'Loading',
};
```

**GOOD:**

```dart
final label = switch (state) {
  Loaded(:final title) => title,
  Initial() || Loading() => 'Loading',
};
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      no_wildcard_on_sealed_or_enum: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/no_wildcard_on_sealed_or_enum
```
