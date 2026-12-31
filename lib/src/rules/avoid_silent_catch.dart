import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class AvoidSilentCatch extends AnalysisRule {
  AvoidSilentCatch()
    : super(
        name: 'avoid_silent_catch',
        description: 'Log, rethrow or use a caught error instead of silently ignoring it.',
      );

  static const code = LintCode(
    'avoid_silent_catch',
    'The caught error is silently ignored.',
    correctionMessage: 'Try logging or rethrowing the error, or catching only the specific exception you expect.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addCatchClause(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitCatchClause(CatchClause node) {
    // Handling a specific exception is a deliberate choice, unless nothing is done with it.
    if (!_catchesEverything(node) && node.body.statements.isNotEmpty) {
      return;
    }
    final finder = _HandlingFinder({
      ?node.exceptionParameter?.declaredFragment?.element,
      ?node.stackTraceParameter?.declaredFragment?.element,
    });
    node.body.accept(finder);
    if (!finder.found) {
      rule.reportAtToken(node.catchKeyword ?? node.onKeyword!);
    }
  }

  bool _catchesEverything(CatchClause node) {
    final type = node.exceptionType?.type;
    final element = type?.element;
    return type == null ||
        type is DynamicType ||
        const {'Object', 'Exception', 'Error'}.contains(element?.name) && element!.library!.isDartCore;
  }
}

class _HandlingFinder extends RecursiveAstVisitor<void> {
  _HandlingFinder(this.parameters);

  final Set<Element> parameters;
  bool found = false;

  /// The number of nested catch clauses and functions around the current node, whose throws don't handle this error.
  int _nesting = 0;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) => found = found || parameters.contains(node.element);

  @override
  void visitRethrowExpression(RethrowExpression node) => found = found || _nesting == 0;

  @override
  void visitThrowExpression(ThrowExpression node) {
    found = found || _nesting == 0;
    super.visitThrowExpression(node);
  }

  @override
  void visitCatchClause(CatchClause node) {
    _nesting++;
    super.visitCatchClause(node);
    _nesting--;
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {
    _nesting++;
    super.visitFunctionExpression(node);
    _nesting--;
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    found = found || isLogger(node.realTarget?.staticType);
    super.visitMethodInvocation(node);
  }
}
