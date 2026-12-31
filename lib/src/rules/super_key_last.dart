import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class SuperKeyLast extends AnalysisRule {
  SuperKeyLast()
    : super(name: 'super_key_last', description: "Put 'super.key' after the widget's own constructor parameters.");

  static const code = LintCode(
    'super_key_last',
    "'super.key' comes before the widget's own parameters.",
    correctionMessage: "Try moving 'super.key' to the end of the parameter list.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addConstructorDeclaration(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) {
    if (!isOrExtends(node.declaredFragment?.element.enclosingElement.thisType, 'Widget', flutterPackages)) {
      return;
    }
    final parameters = node.parameters.parameters;
    final index = parameters.indexWhere((it) => _isSuper(it) && it.isNamed && it.name?.lexeme == 'key');
    if (index >= 0 && parameters.skip(index + 1).any((it) => !_isSuper(it))) {
      rule.reportAtNode(parameters[index]);
    }
  }

  // Checks the element, because analyzer 12 wraps named parameters in another node.
  bool _isSuper(FormalParameter it) => it.declaredFragment?.element is SuperFormalParameterElement;
}
