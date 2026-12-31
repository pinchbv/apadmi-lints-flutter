import 'package:apadmi_lints/src/rules/icon_button_needs_tooltip.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(IconButtonNeedsTooltipTest));
}

@reflectiveTest
class IconButtonNeedsTooltipTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = IconButtonNeedsTooltip();
    super.setUp();
  }

  Future<void> test_noLabel() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!IconButton!](icon: Icon(1));
''');

  Future<void> test_namedConstructor() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!IconButton.filled!](icon: Icon(1));
''');

  Future<void> test_semanticsWithoutLabel() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Semantics(button: true, child: [!IconButton!](icon: Icon(1)));
''');

  Future<void> test_textInCallback() => check(r'''
import 'package:flutter/widgets.dart';

void show(Widget widget) {}

Widget f() => [!IconButton!](icon: Icon(1), onPressed: () => show(Text('Are you sure?')));
''');

  Future<void> test_tooltip_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Icon(1), tooltip: 'Close');
''');

  Future<void> test_iconLabel_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Icon(1, semanticLabel: 'Close'));
''');

  Future<void> test_selectedIconLabel_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Icon(1), selectedIcon: Icon(2, semanticLabel: 'Close'));
''');

  Future<void> test_textAsIcon_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Text('NL'));
''');

  Future<void> test_semanticsAncestor_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Semantics(label: 'Close', child: IconButton(icon: Icon(1)));
''');

  Future<void> test_nullTooltip() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!IconButton!](icon: Icon(1), tooltip: null);
''');

  Future<void> test_nullSemanticsLabel() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Semantics(label: null, child: [!IconButton!](icon: Icon(1)));
''');

  Future<void> test_nullableTooltip_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f(String? tooltip) => IconButton(icon: Icon(1), tooltip: tooltip);
''');
}
