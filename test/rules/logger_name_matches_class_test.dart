import 'package:apadmi_lints/src/rules/logger_name_matches_class.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(LoggerNameMatchesClassTest));
}

@reflectiveTest
class LoggerNameMatchesClassTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = LoggerNameMatchesClass();
    super.setUp();
  }

  Future<void> test_mismatch() => check(r'''
import 'package:logging/logging.dart';

class NewsCubit {
  final log = Logger([!'NewsBloc'!]);
}
''');

  Future<void> test_match_noLint() => check(r'''
import 'package:logging/logging.dart';

class NewsCubit {
  final log = Logger('NewsCubit');
}
''');

  Future<void> test_hierarchicalName_noLint() => check(r'''
import 'package:logging/logging.dart';

class NewsCubit {
  final log = Logger('app.NewsCubit');
}
''');

  Future<void> test_stateUsesWidgetName_noLint() => check(r'''
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

class Sheet extends StatefulWidget {}

class SheetState extends State<Sheet> {
  final log = Logger('Sheet');
}
''');

  Future<void> test_customState_noLint() => check(r'''
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

class Model {}

class Sheet extends StatefulWidget {}

abstract class BaseState<M, T extends StatefulWidget> extends State<T> {}

class _SheetState extends BaseState<Model, Sheet> {
  final _log = Logger('Sheet');
}
''');

  Future<void> test_customState() => check(r'''
import 'package:flutter/widgets.dart';
import 'package:logging/logging.dart';

class Model {}

class Sheet extends StatefulWidget {}

abstract class BaseState<M, T extends StatefulWidget> extends State<T> {}

class _SheetState extends BaseState<Model, Sheet> {
  final _log = Logger([!'Model'!]);
}
''');

  Future<void> test_mixin() => check(r'''
import 'package:logging/logging.dart';

mixin News {
  final log = Logger([!'Other'!]);
}
''');

  Future<void> test_mixin_noLint() => check(r'''
import 'package:logging/logging.dart';

mixin News {
  final log = Logger('News');
}
''');

  Future<void> test_topLevel_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('anything');
''');
}
