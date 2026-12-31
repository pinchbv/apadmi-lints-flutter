import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class ImageNetworkNeedsBuilders extends AnalysisRule {
  ImageNetworkNeedsBuilders()
    : super(
        name: 'image_network_needs_builders',
        description: 'Handle the loading and error states of images loaded with Image.network.',
      );

  static const code = LintCode(
    'image_network_needs_builders',
    "This 'Image.network' has no {0}.",
    correctionMessage: 'Try adding it to show something while the image loads or when it fails.',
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
    if (node.constructorName.name?.name != 'network' || !createsClass(node, 'Image', flutterPackages)) {
      return;
    }
    final missing = ['loadingBuilder', 'errorBuilder'].where((it) => node.argumentList.named(it) == null);
    if (missing.isNotEmpty) {
      rule.reportAtNode(node.constructorName, arguments: [missing.map((it) => "'$it'").join(' or ')]);
    }
  }
}
