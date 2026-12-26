import 'package:apadmi_lints/src/rules/log_error_and_stack.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(LogErrorAndStackTest));
}

@reflectiveTest
class LogErrorAndStackTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = LogErrorAndStack();
    super.setUp();
  }

  Future<void> test_missingBoth() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (e) {
    log.[!severe!]('failed $e');
  }
}
''');

  Future<void> test_missingStack() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (e) {
    log.[!warning!]('failed', e);
  }
}
''');

  Future<void> test_stackPassedAsError() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (e, s) {
    log.[!severe!]('failed $e', s);
  }
}
''');

  Future<void> test_stackPassedAsErrorOutsideCatch() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f(StackTrace s) => log.[!severe!]('failed', s);
''');

  Future<void> test_complete_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (e, s) {
    log.severe('failed', e, s);
  }
}
''');

  Future<void> test_extraMessageNextToCompleteLog_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (e, s) {
    log.severe('failed', e, s);
    log.warning('falling back');
  }
}
''');

  Future<void> test_infoAndOutsideCatch_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  log.warning('odd');
  try {
    run();
  } catch (e) {
    log.info('expected');
  }
}
''');
}
