import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';

/// Base class for rule tests, with mocks of the packages the rules look for.
abstract class ApadmiRuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    newPackage('flutter')
      ..addFile('lib/widgets.dart', _widgets)
      ..addFile('lib/material.dart', "export 'widgets.dart';")
      ..addFile('lib/widget_previews.dart', _previews);
    newPackage('material_ui').addFile('lib/material_ui.dart', _materialUi);
    newPackage('cupertino_ui').addFile('lib/cupertino_ui.dart', 'class CupertinoButton {}');
    newPackage('bloc').addFile('lib/bloc.dart', _bloc);
    newPackage('logging').addFile('lib/logging.dart', _logging);
    super.setUp();
  }

  /// Checks that the rule reports exactly the parts of [code] marked with `[!` and `!]`, in a file at [path].
  Future<void> check(String code, {String path = 'lib/test.dart'}) async {
    final expected = [
      for (final (index, match) in RegExp(r'\[!(.*?)!\]', dotAll: true).allMatches(code).indexed)
        lint(match.start - index * 4, match.group(1)!.length),
    ];
    final source = code.replaceAll('[!', '').replaceAll('!]', '');
    final file = newFile('$testPackageRootPath/$path', source);
    await (expected.isEmpty ? assertNoDiagnosticsInFile(file.path) : assertDiagnosticsInFile(file.path, expected));
  }
}

const _widgets = '''
class Key {}

class BuildContext {}

class Widget {
  const Widget({this.key});
  final Key? key;
}

abstract class StatelessWidget extends Widget {
  const StatelessWidget({super.key});
  Widget build(BuildContext context);
}

abstract class StatefulWidget extends Widget {
  const StatefulWidget({super.key});
}

abstract class State<T extends StatefulWidget> {}

class Text extends Widget {
  const Text(String data);
}

class Icon extends Widget {
  const Icon(Object icon, {String? semanticLabel});
}

class IconButton extends Widget {
  const IconButton({required Widget icon, Widget? selectedIcon, String? tooltip, void Function()? onPressed});
  const IconButton.filled({required Widget icon, String? tooltip});
}

class Semantics extends Widget {
  const Semantics({String? label, bool? button, Widget? child});
}

class Tooltip extends Widget {
  const Tooltip({String? message, Widget? child});
}

class ListView extends Widget {
  ListView({List<Widget> children = const []});
  ListView.builder({required Widget Function(BuildContext, int) itemBuilder});
}

class GridView extends Widget {
  GridView.count({List<Widget> children = const []});
}

class Image extends Widget {
  const Image.network(String src, {Object? loadingBuilder, Object? errorBuilder});
  const Image.asset(String name);
}
''';

const _materialUi = '''
import 'package:flutter/widgets.dart';

class IconButton extends Widget {
  const IconButton({required Widget icon, String? tooltip});
}
''';

const _previews = '''
base class Preview {
  const Preview({String? name});
}

abstract base class MultiPreview {
  const MultiPreview();
}
''';

const _bloc = '''
abstract class BlocBase<S> {
  BlocBase(this.state);
  S state;
  bool get isClosed => false;
  void emit(S state) {}
}

abstract class Cubit<S> extends BlocBase<S> {
  Cubit(super.state);
}

abstract class Bloc<E, S> extends BlocBase<S> {
  Bloc(super.state);
}
''';

const _logging = '''
class Logger {
  Logger(String name);
  void info(Object? message, [Object? error, StackTrace? stackTrace]) {}
  void warning(Object? message, [Object? error, StackTrace? stackTrace]) {}
  void severe(Object? message, [Object? error, StackTrace? stackTrace]) {}
  void shout(Object? message, [Object? error, StackTrace? stackTrace]) {}
}
''';
