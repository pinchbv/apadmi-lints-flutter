import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

class NoWildcardOnSealedOrEnum extends AnalysisRule {
  NoWildcardOnSealedOrEnum()
    : super(
        name: 'no_wildcard_on_sealed_or_enum',
        description: 'List every case when switching over your own enums and sealed classes.',
      );

  static const code = LintCode(
    'no_wildcard_on_sealed_or_enum',
    "This catch-all hides new cases of '{0}' from the exhaustiveness check.",
    correctionMessage: 'Try listing the remaining cases.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _Visitor(this, context);
    registry
      ..addSwitchExpression(this, visitor)
      ..addSwitchStatement(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final AnalysisRule rule;
  final RuleContext context;

  @override
  void visitSwitchExpression(SwitchExpression node) {
    for (final member in node.cases.where((it) => _isCatchAll(it.guardedPattern))) {
      _check(node.expression, member.guardedPattern.beginToken);
    }
  }

  @override
  void visitSwitchStatement(SwitchStatement node) {
    for (final member in node.members) {
      if (member is SwitchDefault || member is SwitchPatternCase && _isCatchAll(member.guardedPattern)) {
        _check(node.expression, member.keyword);
      }
    }
  }

  bool _isCatchAll(GuardedPattern node) {
    final pattern = node.pattern;
    return pattern is WildcardPattern && pattern.type == null && node.whenClause == null;
  }

  void _check(Expression value, Token token) {
    final element = value.staticType?.element;
    final isExhaustive = element is EnumElement || element is ClassElement && element.isSealed;
    // Types from other packages can get new cases in an update, which shouldn't break the build.
    if (isExhaustive && _isOwnType(element)) {
      rule.reportAtToken(token, arguments: [element!.name!]);
    }
  }

  // Compares by file, because libraries in test/ and bin/ don't have a package URI.
  bool _isOwnType(Element? element) {
    final source = element?.library?.firstFragment.source;
    return source != null && (context.package?.contains(source) ?? false);
  }
}
