import 'package:apadmi_lints/src/rules/no_exports.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(NoExportsTest));
}

@reflectiveTest
class NoExportsTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = NoExports();
    super.setUp();
    newFile('$testPackageLibPath/src/a.dart', 'class A {}');
  }

  Future<void> test_barrelFile() => check(path: 'lib/src/barrel.dart', r'''
[!export 'a.dart';!]
[!export 'package:logging/logging.dart' show Logger;!]
''');

  Future<void> test_nextToOtherCode() => check(path: 'lib/src/b.dart', r'''
[!export 'a.dart';!]

class B {}
''');

  Future<void> test_testDirectory() => check(path: 'test/helpers.dart', r'''
[!export 'package:test/src/a.dart';!]
''');

  Future<void> test_import_noLint() => check(path: 'lib/src/b.dart', r'''
import 'a.dart';

final a = A();
''');

  Future<void> test_publicLibrary_noLint() => check(path: 'lib/my_package.dart', r'''
export 'src/a.dart';
''');
}
