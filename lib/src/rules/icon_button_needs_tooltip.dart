import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class IconButtonNeedsTooltip extends AnalysisRule {
  IconButtonNeedsTooltip()
    : super(
        name: 'icon_button_needs_tooltip',
        description: 'Give icon buttons a tooltip or semantic label, so screen readers can announce them.',
      );

  static const code = LintCode(
    'icon_button_needs_tooltip',
    'Screen readers have no label to announce for this icon button.',
    correctionMessage: "Try adding a 'tooltip', or a semantic label to the icon.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (!context.isInTestDirectory) {
      registry.addInstanceCreationExpression(this, _Visitor(this));
    }
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (!createsClass(node, 'IconButton', flutterPackages) || node.argumentList.named('tooltip') != null) {
      return;
    }
    final finder = _LabelFinder();
    for (final name in const ['icon', 'selectedIcon']) {
      node.argumentList.named(name)?.accept(finder);
    }
    if (!finder.found && !_isLabelledByAncestor(node)) {
      rule.reportAtNode(node.constructorName);
    }
  }

  bool _isLabelledByAncestor(AstNode node) {
    for (AstNode? it = node.parent; it != null && it is! FunctionBody; it = it.parent) {
      if (it is InstanceCreationExpression && _isLabel(it)) {
        return true;
      }
    }
    return false;
  }
}

bool _isLabel(InstanceCreationExpression node) =>
    createsClass(node, 'Tooltip', flutterPackages) ||
    createsClass(node, 'Semantics', flutterPackages) && node.argumentList.named('label') != null;

class _LabelFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitArgumentList(ArgumentList node) {
    found = found || node.named('semanticLabel') != null || node.named('semanticsLabel') != null;
    super.visitArgumentList(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    found = found || _isLabel(node) || createsClass(node, 'Text', flutterPackages);
    super.visitInstanceCreationExpression(node);
  }
}
