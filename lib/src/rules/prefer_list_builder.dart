import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class PreferListBuilder extends AnalysisRule {
  PreferListBuilder()
    : super(
        name: 'prefer_list_builder',
        description: 'Build the items of a dynamic list lazily with a builder constructor.',
      );

  static const code = LintCode(
    'prefer_list_builder',
    'All items of this {0} are built at once, even the ones off screen.',
    correctionMessage: "Try using '{0}.builder'.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addInstanceCreationExpression(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name = ['ListView', 'GridView'].where((it) => createsClass(node, it, flutterPackages)).firstOrNull;
    final children = node.argumentList.named('children');
    if (name != null && children != null && _isDynamic(children)) {
      rule.reportAtNode(node.constructorName, arguments: [name]);
    }
  }

  /// Whether the number of items isn't fixed in the code.
  bool _isDynamic(Expression children) =>
      children is ListLiteral ? children.elements.any(_isDynamicElement) : !_isConstant(children);

  bool _isConstant(Expression node) {
    final element = switch (node) {
      Identifier(:final element) || PropertyAccess(propertyName: Identifier(:final element)) => element,
      _ => null,
    };
    final variable = element is PropertyAccessorElement ? element.variable : element;
    return variable is VariableElement && variable.isConst;
  }

  bool _isDynamicElement(CollectionElement element) => switch (element) {
    ForElement() => true,
    SpreadElement() => _isDynamic(element.expression),
    IfElement(:final thenElement, :final elseElement) =>
      _isDynamicElement(thenElement) || elseElement != null && _isDynamicElement(elseElement),
    _ => false,
  };
}
