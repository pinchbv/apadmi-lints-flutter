# no_exports

Import the file that declares the code, instead of a barrel file that exports it.

## Details

Exports hide where the code comes from, make circular imports more likely, and leave several ways to import the same class. The rule reports every `export`, except in the files directly under `lib`, because packages need them there to expose their API.

**BAD:**

```dart
// lib/src/widgets/widgets.dart
export 'header.dart';
export 'footer.dart';
```

**GOOD:**

```dart
import 'package:my_app/src/widgets/footer.dart';
import 'package:my_app/src/widgets/header.dart';
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      no_exports: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/no_exports
```
