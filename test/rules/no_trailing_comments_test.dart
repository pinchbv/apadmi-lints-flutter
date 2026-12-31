import 'package:apadmi_lints/src/rules/no_trailing_comments.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(NoTrailingCommentsTest));
}

@reflectiveTest
class NoTrailingCommentsTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = NoTrailingComments();
    super.setUp();
  }

  Future<void> test_trailing() => check(r'''
final a = 1; [!// one!]
final b = 2;
''');

  Future<void> test_atEndOfFile() => check(r'''
final a = 1; [!// one!]''');

  Future<void> test_insideList() => check(r'''
final a = [
  1, [!// one!]
  2,
];
''');

  Future<void> test_ownLine_noLint() => check(r'''
// one
final a = 1;

/// two
final b = 2;
''');

  Future<void> test_directive_noLint() => check(r'''
final A = 1; // ignore: non_constant_identifier_names
final b = 2; // coverage:ignore-line
''');
}
