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
}
