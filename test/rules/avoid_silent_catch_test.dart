import 'package:apadmi_lints/src/rules/avoid_silent_catch.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(AvoidSilentCatchTest));
}

@reflectiveTest
class AvoidSilentCatchTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = AvoidSilentCatch();
    super.setUp();
  }

  Future<void> test_ignored() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

int f() {
  try {
    run();
  } [!catch!] (_) {
    return 0;
  }
  return 1;
}
''');

  Future<void> test_exceptionType() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

int f() {
  try {
    run();
  } on Exception [!catch!] (_) {
    return 0;
  }
  return 1;
}
''');

  Future<void> test_emptySpecific() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } [!on!] FormatException {}
}
''');

  Future<void> test_specific_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

int f() {
  try {
    run();
  } on FormatException {
    return 0;
  }
  return 1;
}
''');

  Future<void> test_logged_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (_) {
    log.info('expected');
  }
}
''');

  Future<void> test_rethrown_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void f() {
  try {
    run();
  } catch (_) {
    rethrow;
  }
}
''');

  Future<void> test_used_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

void g(Object e) {}

void f() {
  try {
    run();
  } catch (e) {
    g(e);
  }
}
''');
}
