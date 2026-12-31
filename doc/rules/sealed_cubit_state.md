# sealed_cubit_state

Make the base class of a cubit or bloc state sealed.

## Details

The compiler only checks that a `switch` handles every state if the base class is `sealed`. The rule reports the state in the `extends` clause of the cubit, and ignores states that come from another package.

**BAD:**

```dart
abstract class NewsState {}

class NewsCubit extends Cubit<NewsState> {}
```

**GOOD:**

```dart
sealed class NewsState {}

class NewsCubit extends Cubit<NewsState> {}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      sealed_cubit_state: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/sealed_cubit_state
```
