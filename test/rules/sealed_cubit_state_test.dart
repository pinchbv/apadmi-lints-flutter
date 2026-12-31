import 'package:apadmi_lints/src/rules/sealed_cubit_state.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(SealedCubitStateTest));
}

@reflectiveTest
class SealedCubitStateTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = SealedCubitState();
    super.setUp();
  }

  Future<void> test_abstract() => check(r'''
import 'package:bloc/bloc.dart';

abstract class S {}

class C extends Cubit<[!S!]> {
  C(super.state);
}
''');

  Future<void> test_blocState() => check(r'''
import 'package:bloc/bloc.dart';

abstract class S {}

class C extends Bloc<int, [!S!]> {
  C(super.state);
}
''');

  Future<void> test_sealedAndConcrete_noLint() => check(r'''
import 'package:bloc/bloc.dart';

sealed class S {}

class T {}

class C extends Cubit<S> {
  C(super.state);
}

class D extends Cubit<T> {
  D(super.state);
}
''');

  Future<void> test_customBaseClass_noLint() => check(r'''
import 'package:bloc/bloc.dart';

sealed class S {}

abstract class Item {}

abstract class Paging<T, I> extends Cubit<T> {
  Paging(super.state);
}

abstract class C extends Paging<S, Item> {
  C(super.state);
}
''');

  Future<void> test_customBaseClass() => check(r'''
import 'package:bloc/bloc.dart';

abstract class S {}

class Item {}

abstract class Paging<T, I> extends Cubit<T> {
  Paging(super.state);
}

abstract class C extends Paging<[!S!], Item> {
  C(super.state);
}
''');

  Future<void> test_reordered_noLint() => check(r'''
import 'package:bloc/bloc.dart';

sealed class S {}

abstract class E {}

abstract class MyBloc<A, B> extends Cubit<A> {
  MyBloc(super.state);
}

abstract class C extends MyBloc<S, E> {
  C(super.state);
}
''');
}
