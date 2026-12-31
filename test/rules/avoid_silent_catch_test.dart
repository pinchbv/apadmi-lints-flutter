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

  Future<void> test_rethrowInNestedCatch() => check(r'''
void run() {}

void f() {
  try {
    run();
  } [!catch!] (_) {
    try {
      run();
    } catch (_) {
      rethrow;
    }
  }
}
''');

  Future<void> test_throwInNestedCatch() => check(r'''
void run() {}

void f() {
  try {
    run();
  } [!catch!] (_) {
    try {
      run();
    } catch (_) {
      throw Exception();
    }
  }
}
''');

  Future<void> test_throwInCallback() => check(r'''
void Function()? onRetry;

void run() {}

void f() {
  try {
    run();
  } [!catch!] (_) {
    onRetry = () => throw Exception();
  }
}
''');

  Future<void> test_errorUsedInCallback_noLint() => check(r'''
void Function()? onRetry;

void run() {}

void f() {
  try {
    run();
  } catch (e) {
    onRetry = () => print(e);
  }
}
''');

  Future<void> test_errorUsedInNestedCatch_noLint() => check(r'''
void run() {}

void f() {
  try {
    run();
  } catch (e) {
    try {
      run();
    } catch (_) {
      throw e;
    }
  }
}
''');

  Future<void> test_rethrowAfterNestedCatch_noLint() => check(r'''
void run() {}

void f() {
  try {
    run();
  } catch (_) {
    try {
      run();
    } catch (e) {
      print(e);
    }
    rethrow;
  }
}
''');

  Future<void> test_ownErrorClass_noLint() => check(r'''
class Error {}

void run() {}

int f() {
  try {
    run();
    return 1;
  } on Error {
    return 0;
  }
}
''');

  Future<void> test_ownExceptionClass_noLint() => check(r'''
class Exception {}

void run() {}

int f() {
  try {
    run();
    return 1;
  } on Exception {
    return 0;
  }
}
''');

  Future<void> test_coreException() => check(r'''
void run() {}

int f() {
  try {
    run();
    return 1;
  } [!on!] Exception {
    return 0;
  }
}
''');
}
