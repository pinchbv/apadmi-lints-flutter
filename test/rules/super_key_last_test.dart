import 'package:apadmi_lints/src/rules/super_key_last.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(SuperKeyLastTest));
}

@reflectiveTest
class SuperKeyLastTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = SuperKeyLast();
    super.setUp();
  }

  Future<void> test_first() => check(r'''
import 'package:flutter/widgets.dart';

class A extends Widget {
  const A({[!super.key!], required this.b});

  final int b;
}
''');

  Future<void> test_last_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class A extends Widget {
  const A({required this.b, super.key});

  final int b;
}
''');

  Future<void> test_only_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class A extends Widget {
  const A({super.key});
}
''');
}
