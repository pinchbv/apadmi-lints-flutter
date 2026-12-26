# no_flutter_widgets_in_cubit

Keep cubits and blocs free of widgets.

## Details

Presentation logic that depends on widgets or a `BuildContext` is hard to test and reuse. The rule reports imports of the Flutter widgets, Material and Cupertino libraries in files under `lib/` that declare a public cubit or bloc. Files that also declare a widget are ignored.

`package:flutter/foundation.dart` and `package:flutter/services.dart` are allowed.

**BAD:**

```dart
import 'package:flutter/widgets.dart';

class ChatCubit extends Cubit<ChatState> {
  void send(BuildContext context, String message) {}
}
```

**GOOD:**

```dart
class ChatCubit extends Cubit<ChatState> {
  void send(String message) {}
}
```

## Usage

This rule is disabled by default. Enable it in the root `analysis_options.yaml`:

```yaml
plugins:
  apadmi_lints:
    version: ^3.1.0
    diagnostics:
      no_flutter_widgets_in_cubit: true
```

Suppress a single occurrence with an ignore comment:

```dart
// ignore: apadmi_lints/no_flutter_widgets_in_cubit
```
