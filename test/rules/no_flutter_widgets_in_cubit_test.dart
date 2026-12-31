import 'package:apadmi_lints/src/rules/no_flutter_widgets_in_cubit.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(NoFlutterWidgetsInCubitTest));
}

@reflectiveTest
class NoFlutterWidgetsInCubitTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = NoFlutterWidgetsInCubit();
    super.setUp();
  }

  Future<void> test_widgetsImport() => check(r'''
import 'package:bloc/bloc.dart';
import [!'package:flutter/widgets.dart'!];

class C extends Cubit<Key?> {
  C(super.state);
}
''');

  Future<void> test_widgetWithoutCubit_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Key? key;
''');

  Future<void> test_libraryWithWidget_noLint() => check(r'''
import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';

class C extends Cubit<int> {
  C(super.state);
}

class W extends Widget {}
''');

  Future<void> test_mixinOnCubit() => check(r'''
import 'package:bloc/bloc.dart';
import [!'package:flutter/widgets.dart'!];

mixin M on Cubit<int> {
  void f(BuildContext context) {}
}
''');

  Future<void> test_otherMixin_noLint() => check(r'''
import 'package:flutter/widgets.dart';

mixin M {
  void f(BuildContext context) {}
}
''');

  Future<void> test_materialUiAndCupertinoUi() => check(r'''
import 'package:bloc/bloc.dart';
import [!'package:cupertino_ui/cupertino_ui.dart'!];
import [!'package:material_ui/material_ui.dart'!];

class C extends Cubit<int> {
  C() : super(0);

  void f(IconButton button, CupertinoButton other) {}
}
''');
}
