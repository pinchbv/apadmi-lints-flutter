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

  Future<void> test_throwCaughtByNestedCatchAll() => check(r'''
void run() {}

Object? f(Object? cached) {
  try {
    run();
  } [!catch!] (_) {
    try {
      if (cached == null) throw Exception();
      return cached;
    } catch (e) {
      print(e);
    }
  }
  return null;
}
''');

  Future<void> test_throwNotCaughtByNestedTyped_noLint() => check(r'''
class Other implements Exception {}

void run() {}

Object? f(Object? cached) {
  try {
    run();
  } catch (_) {
    try {
      if (cached == null) throw Exception();
      run();
    } on Other {
      run();
    }
  }
  return null;
}
''');

  Future<void> test_throwInNestedFinally_noLint() => check(r'''
void run() {}

Object? f(Object? cached) {
  try {
    run();
  } catch (_) {
    try {
      throw Exception();
    } finally {
      run();
    }
  }
  return null;
}
''');

  Future<void> test_errorUsedInNestedTry_noLint() => check(r'''
void run() {}

Object? f(Object? cached) {
  try {
    run();
  } catch (e) {
    try {
      throw e;
    } catch (e2) {
      print(e2);
    }
  }
  return null;
}
''');

  Future<void> test_logInNestedCatch() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

Object? f(Object? cached) {
  try {
    run();
  } [!catch!] (_) {
    try {
      return cached;
    } catch (e, s) {
      log.severe('no cache', e, s);
    }
  }
  return null;
}
''');

  Future<void> test_logInNestedTry_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void run() {}

Object? f(Object? cached) {
  try {
    run();
  } catch (_) {
    try {
      log.warning('using the cache');
      return cached;
    } catch (e) {
      print(e);
    }
  }
  return null;
}
''');

  Future<void> test_logInCallback_noLint() => check(r'''
import 'package:logging/logging.dart';

final log = Logger('x');
void later(void Function() f) {}

void run() {}

Object? f(Object? cached) {
  try {
    run();
  } catch (_) {
    later(() => log.warning('failed'));
  }
  return null;
}
''');

  Future<void> test_coreError() => check(r'''
void run() {}

int f() {
  try {
    run();
    return 1;
  } [!on!] Error {
    return 0;
  }
}
''');

  Future<void> test_coreObject() => check(r'''
void run() {}

int f() {
  try {
    run();
    return 1;
  } [!on!] Object {
    return 0;
  }
}
''');
}
