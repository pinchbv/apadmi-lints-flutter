# logger_name_matches_class

Name a logger after the class that owns it, so its output is easy to find.

## Details

The rule checks `Logger` fields from `package:logging`. A `State` can use the name of its widget, and hierarchical names such as `app.NewsCubit` are compared by their last part.

**BAD:**

```dart
class NewsCubit extends Cubit<NewsState> {
  final _log = Logger('NewsBloc');
}
```

**GOOD:**

```dart
class NewsCubit extends Cubit<NewsState> {
  final _log = Logger('NewsCubit');
}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      logger_name_matches_class: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/logger_name_matches_class
```
