import 'package:apadmi_lints/src/rules/avoid_returning_widgets.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(AvoidReturningWidgetsTest));
}

@reflectiveTest
class AvoidReturningWidgetsTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = AvoidReturningWidgets();
    super.setUp();
  }

  Future<void> test_topLevelFunction() => check(r'''
import 'package:flutter/widgets.dart';

Widget [!buildHeader!]() => const Text('header');
''');

  Future<void> test_topLevelGetter() => check(r'''
import 'package:flutter/widgets.dart';

Widget get [!header!] => const Text('header');
''');

  Future<void> test_localFunction() => check(r'''
import 'package:flutter/widgets.dart';

void main() {
  Widget [!helper!]() => const Text('helper');
  helper();
}
''');

  Future<void> test_instanceMethod() => check(r'''
import 'package:flutter/widgets.dart';

class MyWidget extends StatelessWidget {
  const MyWidget();

  @override
  Widget build(BuildContext context) => body(context);

  Widget [!body!](BuildContext context) => const Text('body');
}
''');

  Future<void> test_instanceGetter() => check(r'''
import 'package:flutter/widgets.dart';

class MyWidget extends StatelessWidget {
  const MyWidget();

  @override
  Widget build(BuildContext context) => spacer;

  Widget get [!spacer!] => const Text('spacer');
}
''');

  Future<void> test_staticMethod() => check(r'''
import 'package:flutter/widgets.dart';

class WidgetFactory {
  static Widget [!create!]() => const Text('created');
}
''');

  Future<void> test_widgetSubtypeReturn() => check(r'''
import 'package:flutter/widgets.dart';

Text [!buildTitle!]() => const Text('title');
''');

  Future<void> test_buildOverride_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class MyWidget extends StatelessWidget {
  const MyWidget();

  @override
  Widget build(BuildContext context) => const Text('body');
}
''');

  Future<void> test_nonWidgetReturn_noLint() => check(r'''
String buildGreeting() => 'Hello';
''');

  Future<void> test_setter_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class Holder {
  Widget current = const Widget();

  set widget(Widget value) {
    current = value;
  }
}
''');

  Future<void> test_widgetTypedVariable_noLint() => check(r'''
import 'package:flutter/widgets.dart';

const Widget empty = Widget();
''');

  Future<void> test_nonFlutterWidgetClass_noLint() => check(r'''
class Widget {
  const Widget();
}

Widget buildHeader() => const Widget();
''');

  Future<void> test_preview_noLint() => check(r'''
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

final class ThemedPreview extends Preview {
  const ThemedPreview();
}

@Preview()
Widget preview() => const Text('preview');

@ThemedPreview()
Widget themedPreview() => const Text('preview');
''');

  Future<void> test_testDirectory_noLint() => check(path: 'test/helper_test.dart', r'''
import 'package:flutter/widgets.dart';

Widget buildSubject() => const Text('subject');
''');

  Future<void> test_operator_noLint() => check(r'''
import 'package:flutter/widgets.dart';

class A {
  Widget operator [](int i) => const Text('a');
}
''');

  Future<void> test_previewMethod_noLint() => check(r'''
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

class A {
  @Preview()
  static Widget preview() => const Text('a');
}
''');

  Future<void> test_otherAnnotation() => check(r'''
import 'package:flutter/widgets.dart';

@deprecated
Widget [!title!]() => const Text('a');
''');

  Future<void> test_multiPreview_noLint() => check(r'''
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

final class Themes extends MultiPreview {
  const Themes();
}

@Themes()
Widget preview() => const Text('a');
''');
}
