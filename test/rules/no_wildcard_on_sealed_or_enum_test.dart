import 'package:apadmi_lints/src/rules/no_wildcard_on_sealed_or_enum.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(NoWildcardOnSealedOrEnumTest));
}

@reflectiveTest
class NoWildcardOnSealedOrEnumTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = NoWildcardOnSealedOrEnum();
    newPackage('other').addFile('lib/e.dart', 'enum E { a, b }');
    super.setUp();
  }

  Future<void> test_enumExpression() => check(r'''
enum E { a, b }

int f(E e) => switch (e) { E.a => 1, [!_!] => 2 };
''');

  Future<void> test_sealedStatement() => check(r'''
sealed class S {}

class A extends S {}

class B extends S {}

void f(S s) {
  switch (s) {
    case A():
      print(1);
    [!default!]:
      print(2);
  }
}
''');

  Future<void> test_nullableEnum() => check(r'''
enum E { a, b }

int f(E? e) => switch (e) { E.a => 1, [!_!] => 2 };
''');

  Future<void> test_exhaustive_noLint() => check(r'''
enum E { a, b }

int f(E e) => switch (e) { E.a => 1, E.b => 2 };
''');

  Future<void> test_otherTypes_noLint() => check(r'''
int f(int e) => switch (e) { 1 => 1, _ => 2 };
''');

  Future<void> test_guardedWildcard_noLint() => check(r'''
enum E { a, b }

int f(E e, bool x) => switch (e) { _ when x => 0, E.a => 1, E.b => 2 };
''');

  Future<void> test_ownTypeInTestDirectory() {
    newFile('$testPackageLibPath/e.dart', 'enum E { a, b }');
    return check(path: 'test/a_test.dart', r'''
import 'package:test/e.dart';

int f(E e) => switch (e) { E.a => 1, [!_!] => 2 };
''');
  }

  Future<void> test_typeDeclaredInTestDirectory() => check(path: 'test/a_test.dart', r'''
enum E { a, b }

int f(E e) => switch (e) { E.a => 1, [!_!] => 2 };
''');

  Future<void> test_sdkTypeInTestDirectory_noLint() => check(path: 'test/a_test.dart', r'''
int f(num e) => switch (e) { int() => 1, _ => 2 };
''');

  Future<void> test_otherPackage_noLint() => check(r'''
import 'package:other/e.dart';

int f(E e) => switch (e) { E.a => 1, _ => 2 };
''');

  Future<void> test_sdkTypeInScript_noLint() => check(path: 'tool/a.dart', r'''
int f(num e) => switch (e) { int() => 1, _ => 2 };
''');

  Future<void> test_finalWildcard() => check(r'''
enum E { a, b }

int f(E e) => switch (e) { E.a => 1, [!final!] _ => 2 };
''');

  Future<void> test_variableCatchAll() => check(r'''
enum E { a, b }

int f(E e) => switch (e) { E.a => 1, [!final!] other => other.index };
''');

  Future<void> test_variableCatchAllStatement() => check(r'''
enum E { a, b }

void f(E e) {
  switch (e) {
    case E.a:
      print(1);
    [!case!] var other:
      print(other);
  }
}
''');
}
