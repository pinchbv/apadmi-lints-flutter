import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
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
    final finder = _CompleteLogFinder();
    catchClause.body.accept(finder);
    if (!finder.found) {
      rule.reportAtNode(node.methodName);
    }
  }
}

bool _isErrorLog(MethodInvocation node) =>
    const {'warning', 'severe', 'shout'}.contains(node.methodName.name) && isLogger(node.realTarget?.staticType);

class _CompleteLogFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitMethodInvocation(MethodInvocation node) {
    found = found || _isErrorLog(node) && node.argumentList.positional.length > 2;
    super.visitMethodInvocation(node);
  }
}
