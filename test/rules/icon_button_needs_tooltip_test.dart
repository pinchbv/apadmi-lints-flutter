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

  Future<void> test_tooltip_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Icon(1), tooltip: 'Close');
''');

  Future<void> test_iconLabel_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => IconButton(icon: Icon(1, semanticLabel: 'Close'));
''');

  Future<void> test_semanticsAncestor_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Semantics(label: 'Close', child: IconButton(icon: Icon(1)));
''');
}
