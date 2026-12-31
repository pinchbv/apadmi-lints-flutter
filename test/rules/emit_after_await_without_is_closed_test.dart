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

  Future<void> test_afterExhaustiveEnumSwitch_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

enum E { a, b }

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(E value) async {
    await load();
    switch (value) {
      case E.a:
        if (isClosed) return;
      case E.b:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_afterExhaustiveNullableEnumSwitch_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

enum E { a, b }

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(E? value) async {
    await load();
    switch (value) {
      case E.a:
        if (isClosed) return;
      case E.b:
        if (isClosed) return;
      case null:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_afterExhaustiveSealedSwitch_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

sealed class S {}

class A extends S {}

class B extends S {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(S value) async {
    await load();
    switch (value) {
      case A():
        if (isClosed) return;
      case B():
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_afterExhaustiveBoolSwitch_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(bool value) async {
    await load();
    switch (value) {
      case true:
        if (isClosed) return;
      case false:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_afterSwitchWithWildcard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    await load();
    switch (value) {
      case 1:
        if (isClosed) return;
      case _:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_afterSwitchWithGuardedWildcard() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    await load();
    switch (value) {
      case 1:
        if (isClosed) return;
      case _ when value > 5:
        if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_afterSwitchWithoutDefault() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    await load();
    switch (value) {
      case 1:
        if (isClosed) return;
      case 2:
        if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_afterExhaustiveSwitchWithUncheckedCase() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

enum E { a, b }

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(E value) async {
    await load();
    switch (value) {
      case E.a:
        if (isClosed) return;
      case E.b:
        print(1);
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_ifCaseGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (await load() case final x? when !isClosed) emit(x);
  }
}
''');

  Future<void> test_ifCaseWithoutGuard() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (await load() case final x?) [!emit!](x);
  }
}
''');

  Future<void> test_awaitInIfCaseGuard() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (value case final x? when await isValid(x)) [!emit!](x);
  }
}
''');

  Future<void> test_ifCaseGuardElse() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (await load() case final x? when !isClosed) {
      emit(x);
    } else {
      [!emit!](0);
    }
  }
}
''');

  Future<void> test_afterIfCaseGuardReturns() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (await load() case final x? when isClosed) return;
    [!emit!](1);
  }
}
''');

  Future<void> test_afterCatchAllIfCaseGuardReturns_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    if (await load() case final x when isClosed) return;
    emit(1);
  }
}
''');

  Future<void> test_ifCaseGuardInCollection_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    print([if (await load() case final x? when !isClosed) emit(x)]);
  }
}
''');

  Future<void> test_awaitInIfCaseGuardInCollection() => check(r'''
import 'package:bloc/bloc.dart';

Future<int?> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int? value) async {
    print([if (value case final x? when await isValid(x)) [!emit!](x)]);
  }
}
''');

  Future<void> test_earlierCatchAllGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    switch (await load()) {
      case _ when isClosed:
        return;
      default:
        emit(1);
    }
  }
}
''');

  Future<void> test_earlierGuardWithPattern() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    switch (await load()) {
      case 1 when isClosed:
        return;
      default:
        [!emit!](1);
    }
  }
}
''');

  Future<void> test_awaitInEarlierGuard() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    switch (value) {
      case 1 when await isValid(value):
        return;
      default:
        [!emit!](1);
    }
  }
}
''');

  Future<void> test_awaitInUnrelatedCase_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    switch (value) {
      case 1:
        await load();
      default:
        emit(1);
    }
  }
}
''');

  Future<void> test_afterSwitchWithCatchAllGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    switch (await load()) {
      case _ when isClosed:
        return;
      case 1:
        print(1);
    }
    emit(1);
  }
}
''');

  Future<void> test_earlierCatchAllGuardInExpression_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    return switch (await load()) {
      _ when isClosed => null,
      _ => emit(1),
    };
  }
}
''');

  Future<void> test_earlierGuardWithPatternInExpression() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    return switch (await load()) {
      1 when isClosed => null,
      _ => [!emit!](1),
    };
  }
}
''');

  Future<void> test_awaitInEarlierGuardInExpression() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

Future<bool> isValid(int value) async => true;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value) async {
    return switch (value) {
      1 when await isValid(value) => null,
      _ => [!emit!](1),
    };
  }
}
''');

  Future<void> test_labeledBreak() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    outer:
    for (final a in items) {
      for (final b in items) {
        await load();
        if (b == a) break outer;
      }
      if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_labeledContinue() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    outer:
    for (final a in items) {
      for (final b in items) {
        await load();
        if (b == a) continue outer;
      }
      if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_unlabeledBreakBeforeCheck_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    for (final a in items) {
      for (final b in items) {
        await load();
        if (b == a) break;
      }
      if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_breakOutOfLabeledBlock() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    outer:
    {
      await load();
      if (value == 1) break outer;
      if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_continueToLaterCase() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    switch (value) {
      case 1:
        await load();
        continue other;
      other:
      case 2:
        [!emit!](1);
    }
  }
}
''');

  Future<void> test_continueToEarlierCase() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    switch (value) {
      other:
      case 1:
        [!emit!](1);
      case 2:
        await load();
        continue other;
    }
  }
}
''');

  Future<void> test_breakThroughFinallyWithAwait() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    for (final _ in items) {
      try {
        break;
      } finally {
        await load();
      }
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_continueThroughFinallyWithAwait() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    for (final _ in items) {
      try {
        continue;
      } finally {
        await load();
      }
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_breakThroughFinallyWithCheck_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    for (final _ in items) {
      try {
        await load();
        break;
      } finally {
        if (isClosed) return;
      }
    }
    emit(1);
  }
}
''');

  Future<void> test_breakInsideTryWithFinally_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    try {
      for (final _ in items) {
        await load();
        break;
      }
      if (isClosed) return;
    } finally {
      print(1);
    }
    emit(1);
  }
}
''');

  Future<void> test_labeledBreakThroughFinallyWithAwait() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items) async {
    outer:
    for (final _ in items) {
      for (final _ in items) {
        try {
          break outer;
        } finally {
          await load();
        }
      }
      if (isClosed) return;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_awaitForInCollectionInTry() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    try {
      print([await for (final x in stream) x]);
    } catch (_) {
      [!emit!](1);
    }
  }
}
''');

  Future<void> test_afterWhileTrue_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    while (true) {
      if (isClosed) return;
      if (value == 1) break;
      await load();
    }
    emit(1);
  }
}
''');

  Future<void> test_afterEndlessFor_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    for (;;) {
      if (isClosed) return;
      if (value == 1) break;
      await load();
    }
    emit(1);
  }
}
''');

  Future<void> test_afterDoWhileTrue_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    do {
      if (isClosed) return;
      if (value == 1) break;
      await load();
    } while (true);
    emit(1);
  }
}
''');

  Future<void> test_breakAfterAwaitInWhileTrue() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    while (true) {
      await load();
      if (value == 1) break;
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_afterWhileWithCondition() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, Stream<int> stream) async {
    while (value > 1) {
      if (isClosed) return;
      await load();
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_awaitForInProvesByOperands() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (!isClosed && [await for (final x in stream) x].isEmpty) [!emit!](1);
  }
}
''');

  Future<void> test_awaitForBeforeFinally() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    try {
      print([await for (final x in stream) x]);
    } finally {
      [!emit!](1);
    }
  }
}
''');

  Future<void> test_wildcard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    switch (value) {
      case 1:
        return;
      case _:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');

  Future<void> test_breakInFinallySwallowsError() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    for (final _ in items) {
      try {
        await load();
        if (isClosed) return;
      } finally {
        break;
      }
    }
    [!emit!](1);
  }
}
''');

  Future<void> test_breakInFinallyNoAwait_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    for (final _ in items) {
      try {
        print(1);
      } finally {
        break;
      }
    }
    emit(1);
  }
}
''');

  Future<void> test_checkBeforeBreakInFinally_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    for (final _ in items) {
      try {
        await load();
      } finally {
        if (isClosed) return;
        break;
      }
    }
    emit(1);
  }
}
''');

  Future<void> test_superEmitBypassesOverride() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  @override
  void emit(int state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    super.[!emit!](1);
  }
}
''');

  Future<void> test_superEmitChecked_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  @override
  void emit(int state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (isClosed) return;
    super.emit(1);
  }
}
''');

  Future<void> test_overrideChecks_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<void> load() async {}

class C extends Cubit<int> {
  C() : super(0);

  @override
  void emit(int state) {
    if (isClosed) return;
    super.emit(state);
  }

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    emit(1);
  }
}
''');

  Future<void> test_yield() => check(r'''
import 'package:bloc/bloc.dart';

class C extends Cubit<int> {
  C() : super(0);

  Stream<int> f() async* {
    yield 1;
    [!emit!](1);
  }
}
''');

  Future<void> test_yieldInTry() => check(r'''
import 'package:bloc/bloc.dart';

class C extends Cubit<int> {
  C() : super(0);

  Stream<int> f(Stream<int> other) async* {
    try {
      yield* other;
    } catch (_) {
      [!emit!](1);
    }
  }
}
''');

  Future<void> test_ternaryGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    isClosed ? null : emit(1);
  }
}
''');

  Future<void> test_ternaryWrongBranch() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    isClosed ? [!emit!](1) : null;
  }
}
''');

  Future<void> test_negatedTernaryGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    !isClosed ? emit(1) : null;
  }
}
''');

  Future<void> test_thisIsClosed_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (this.isClosed) return;
    emit(1);
  }
}
''');

  Future<void> test_thisIsClosedWrongBranch() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (this.isClosed) [!emit!](1);
  }
}
''');

  Future<void> test_parenthesizedGuard_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (!(isClosed)) emit(1);
  }
}
''');

  Future<void> test_returnIfClosedOrOther_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (isClosed || value == 1) return;
    emit(1);
  }
}
''');

  Future<void> test_returnIfClosedAndOther() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (isClosed && value == 1) return;
    [!emit!](1);
  }
}
''');

  Future<void> test_emitIfOpenOrOther() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    if (!isClosed || value == 1) [!emit!](1);
  }
}
''');

  Future<void> test_whileOpen_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    while (!isClosed) {
      emit(1);
      await load();
    }
  }
}
''');

  Future<void> test_doWhileOpen() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    do {
      await load();
      [!emit!](1);
    } while (!isClosed);
  }
}
''');

  Future<void> test_afterDoWhileClosed_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    do {
      await load();
    } while (isClosed);
    emit(1);
  }
}
''');

  Future<void> test_doWhileCheckBeforeNextRound_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    do {
      emit(1);
      await load();
    } while (!isClosed);
  }
}
''');

  Future<void> test_awaitInForUpdater() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    for (var i = 0; i < 3; i = await load()) {
      [!emit!](1);
    }
  }
}
''');

  Future<void> test_awaitForWithCheck_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await for (final x in stream) {
      if (isClosed) return;
      emit(x);
    }
  }
}
''');

  Future<void> test_awaitForInTry() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    try {
      await for (final x in stream) {
        print(x);
      }
    } catch (_) {
      [!emit!](1);
    }
  }
}
''');

  Future<void> test_syncForInTry_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    try {
      for (final x in items) {
        print(x);
      }
    } catch (_) {
      emit(1);
    }
  }
}
''');

  Future<void> test_afterFinallyThatReturns_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    try {
      await load();
    } finally {
      return;
    }
  }
}
''');

  Future<void> test_afterThrow_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    if (value == 1) {
      await load();
      throw Exception();
    }
    emit(1);
  }
}
''');

  Future<void> test_afterRethrow_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    try {
      print(1);
    } catch (_) {
      await load();
      rethrow;
    }
    emit(1);
  }
}
''');

  Future<void> test_defaultAfterChecks_noLint() => check(r'''
import 'package:bloc/bloc.dart';

Future<int> load() async => 1;

class C extends Cubit<int> {
  C() : super(0);

  Future<void> f(int value, List<int> items, Stream<int> stream) async {
    await load();
    switch (value) {
      case 1:
        if (isClosed) return;
      default:
        if (isClosed) return;
    }
    emit(1);
  }
}
''');
}
