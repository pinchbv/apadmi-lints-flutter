# log_error_and_stack

Pass the caught error and its stack trace to the logger as separate arguments.

## Details

Interpolating the error in the message loses the stack trace, and tools like Crashlytics can't group the errors. Passing the stack trace as the second argument is worse: it's then logged as the error.

The rule checks the `warning`, `severe` and `shout` methods of `Logger` from `package:logging`. One complete log per `catch` is enough, other logs next to it can be plain messages.

**BAD:**

```dart
} catch (e, s) {
  _log.severe('Failed to load the news: $e', s);
}
```

**GOOD:**

```dart
} catch (e, s) {
  _log.severe('Failed to load the news', e, s);
}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      log_error_and_stack: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/log_error_and_stack
```
