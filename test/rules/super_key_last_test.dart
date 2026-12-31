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

  Future<void> test_notAWidget_noLint() => check(r'''
class Entry {
  const Entry({this.key});
  final int? key;
}

class CacheEntry extends Entry {
  const CacheEntry({super.key, required this.b});
  final int b;
}
''');

  Future<void> test_statefulWidget() => check(r'''
import 'package:flutter/widgets.dart';

class A extends StatefulWidget {
  const A({[!super.key!], required this.b});
  final int b;
}
''');

  Future<void> test_customBaseWidget() => check(r'''
import 'package:flutter/widgets.dart';

abstract class Base extends StatelessWidget {
  const Base({super.key});
}

abstract class A extends Base {
  const A({[!super.key!], required this.b});
  final int b;
}
''');

  Future<void> test_otherSuperParameterFirst_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class Base extends Widget {
  const Base({this.a, super.key});
  final int? a;
}

class A extends Base {
  const A({super.a, required this.b, super.key});
  final int b;
}
''');

  Future<void> test_ownKeyParameter_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class A extends Widget {
  const A({Key? key, required this.b}) : super(key: key);
  final int b;
}
''');
}
