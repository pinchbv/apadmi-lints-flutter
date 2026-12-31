import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';

/// Base class for rule tests, with mocks of the packages the rules look for.
abstract class ApadmiRuleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    newPackage('flutter').addFile('lib/widgets.dart', _widgets);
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
