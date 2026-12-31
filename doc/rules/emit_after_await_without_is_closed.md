# emit_after_await_without_is_closed

Check `isClosed` before emitting after an `await`.

## Details

The user can leave the screen while a cubit awaits something. The cubit is then closed, and calling `emit` throws a `StateError`.

The rule follows the control flow of a method, including branches, loops and `try` blocks. It only reports the first unsafe `emit`, since the ones right after it are safe if that one succeeds. It doesn't report classes that override `emit`, or the emitter of a `Bloc` event handler.

**BAD:**

```dart
Future<void> load() async {
  final news = await _repository.getNews();
  emit(NewsLoaded(news));
}
```

**GOOD:**

```dart
Future<void> load() async {
  final news = await _repository.getNews();
  if (isClosed) return;
  emit(NewsLoaded(news));
}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      emit_after_await_without_is_closed: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/emit_after_await_without_is_closed
```
