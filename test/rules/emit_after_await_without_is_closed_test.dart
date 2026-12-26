import 'package:apadmi_lints/src/rules/emit_after_await_without_is_closed.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(EmitAfterAwaitWithoutIsClosedTest));
}

@reflectiveTest
class EmitAfterAwaitWithoutIsClosedTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = EmitAfterAwaitWithoutIsClosed();
    super.setUp();
  }

  Future<void> test_afterAwait() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    [!emit!](1);
  }
}
''');

  Future<void> test_onlyFirstEmitReported() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    [!emit!](1);
    emit(2);
  }
}
''');

  Future<void> test_awaitAfterCheck() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    if (isClosed) return;
    await load();
    [!emit!](1);
  }
}
''');

  Future<void> test_afterGuardedEmit() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    if (!isClosed) emit(1);
    [!emit!](2);
  }
}
''');

  Future<void> test_inCatch() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    try {
      await load();
      if (isClosed) return;
      emit(1);
    } catch (_) {
      [!emit!](2);
    }
  }
}
''');

  Future<void> test_inFinally() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    try {
      await load();
    } finally {
      [!emit!](2);
    }
  }
}
''');

  Future<void> test_secondLoopIteration() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    for (final item in items) {
      [!emit!](item);
      await load();
    }
  }
}
''');

  Future<void> test_oneBranchAwaits() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    if (ready) await load();
    [!emit!](1);
  }
}
''');

  Future<void> test_afterSwitchCaseAwaits() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    switch (items.length) {
      case 1:
        await load();
      default:
        break;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_awaitFor() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await for (final item in Stream.fromIterable(items)) {
      [!emit!](item);
    }
  }
}
''');

  Future<void> test_awaitInArgument() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    [!emit!](await Future.value(1));
  }
}
''');

  Future<void> test_inAsyncClosure() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    items.forEach((item) async {
      await load();
      [!emit!](item);
    });
  }
}
''');

  Future<void> test_mixin() => check(r'''
import 'package:bloc/bloc.dart';

mixin M on Cubit<int> {
  Future<void> f() async {
    await null;
    [!emit!](1);
  }
}
''');

  Future<void> test_earlyReturn_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    if (isClosed) return;
    emit(1);
    emit(2);
  }
}
''');

  Future<void> test_earlyReturnWithOr_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    if (isClosed || !ready) return;
    emit(1);
  }
}
''');

  Future<void> test_guard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    if (!isClosed && ready) emit(1);
  }
}
''');

  Future<void> test_elseBranch_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    if (this.isClosed) {
      return;
    } else {
      emit(1);
    }
  }
}
''');

  Future<void> test_conditionalAndLogical_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    await load();
    isClosed ? null : emit(1);
  }
}
''');

  Future<void> test_beforeAwait_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    emit(1);
    await load();
  }
}
''');

  Future<void> test_awaitInBranchThatReturns_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    if (ready) {
      await load();
      return;
    }
    emit(1);
  }
}
''');

  Future<void> test_checkInLoop_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  bool get ready => true;

  Future<void> f(List<int> items) async {
    for (final item in items) {
      await load();
      if (isClosed) return;
      emit(item);
    }
  }
}
''');

  Future<void> test_overriddenEmit_noLint() => check(r'''
import 'package:bloc/bloc.dart';

class C extends Cubit<int> {
  C() : super(0);

  @override
  void emit(int state) {
    if (!isClosed) super.emit(state);
  }

  Future<void> f() async {
    await null;
    emit(1);
  }
}
''');

  Future<void> test_blocEmitter_noLint() => check(r'''
Future<void> f(void Function(int) emit) async {
  await null;
  emit(1);
}
''');
}
