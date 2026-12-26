import 'package:apadmi_lints/src/rules/prefer_list_builder.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(PreferListBuilderTest));
}

@reflectiveTest
class PreferListBuilderTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = PreferListBuilder();
    super.setUp();
  }

  Future<void> test_mappedItems() => check(r'''
import 'package:flutter/widgets.dart';

Widget f(List<String> items) => [!ListView!](children: items.map((it) => Text(it)).toList());
''');

  Future<void> test_forElement() => check(r'''
import 'package:flutter/widgets.dart';

Widget f(List<String> items) => [!GridView.count!](children: [for (final it in items) Text(it)]);
''');

  Future<void> test_spread() => check(r'''
import 'package:flutter/widgets.dart';

Widget f(List<Widget> items) => [!ListView!](children: [const Text('a'), ...items]);
''');

  Future<void> test_fixed_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f(bool b) => ListView(children: [const Text('a'), if (b) const Text('b'), ...[const Text('c')]]);
''');

  Future<void> test_builder_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => ListView.builder(itemBuilder: (_, i) => Text('$i'));
''');
}
