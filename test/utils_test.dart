import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:apadmi_lints/src/utils.dart';
import 'package:test/test.dart';

void main() {
  test('named ignores a misplaced await while typing', () {
    final result = parseString(content: 'final x = f(a, await label: b);', throwIfDiagnostics: false);
    final finder = _ArgumentsFinder();
    result.unit.accept(finder);
    expect(finder.arguments!.named('label'), isNull);
  });
}

class _ArgumentsFinder extends RecursiveAstVisitor<void> {
  ArgumentList? arguments;

  @override
  void visitArgumentList(ArgumentList node) => arguments ??= node;
}
