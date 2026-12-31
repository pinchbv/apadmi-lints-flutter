import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class LogErrorAndStack extends AnalysisRule {
  LogErrorAndStack()
    : super(
        name: 'log_error_and_stack',
        description: 'Pass the caught error and its stack trace to the logger as separate arguments.',
      );

  static const code = LintCode(
    'log_error_and_stack',
    "The logger doesn't receive the caught error and its stack trace.",
    correctionMessage: "Try passing them as the second and third arguments: 'log.severe(message, error, stackTrace)'.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addMethodInvocation(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!_isErrorLog(node)) {
      return;
    }
    final arguments = node.argumentList.positional;
    if (arguments.length > 1 && (arguments[1].staticType?.element?.name == 'StackTrace')) {
      rule.reportAtNode(node.methodName);
      return;
    }
    final catchClause = node.thisOrAncestorOfType<CatchClause>();
    if (catchClause == null || arguments.length > 2) {
      return;
    }
    // One complete log per catch is enough, the others can be plain messages.
    final finder = _CompleteLogFinder(catchClause.exceptionParameter?.declaredFragment?.element);
    catchClause.body.accept(finder);
    if (!finder.found) {
      rule.reportAtNode(node.methodName);
    }
  }
}

bool _isErrorLog(MethodInvocation node) =>
    const {'warning', 'severe', 'shout'}.contains(node.methodName.name) && isLogger(node.realTarget?.staticType);

class _CompleteLogFinder extends RecursiveAstVisitor<void> {
  _CompleteLogFinder(this.error);

  /// The error of the catch clause that is searched.
  final Element? error;
  bool found = false;
  bool _inFunction = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final arguments = node.argumentList.positional;
    found = found || _isErrorLog(node) && arguments.length > 2 && (!_inFunction || _isOwnError(arguments[1]));
    super.visitMethodInvocation(node);
  }

  // A callback can also log an error of its own.
  bool _isOwnError(Expression node) => error != null && node is SimpleIdentifier && node.element == error;

  // A nested catch logs its own error.
  @override
  void visitCatchClause(CatchClause node) {}

  @override
  void visitFunctionExpression(FunctionExpression node) {
    final wasInFunction = _inFunction;
    _inFunction = true;
    super.visitFunctionExpression(node);
    _inFunction = wasInFunction;
  }
}
