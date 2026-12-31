import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class SealedCubitState extends AnalysisRule {
  SealedCubitState()
    : super(
        name: 'sealed_cubit_state',
        description: 'Make the base class of a cubit state sealed, so switches over it are exhaustive.',
      );

  static const code = LintCode(
    'sealed_cubit_state',
    "The state class '{0}' is abstract but not sealed.",
    correctionMessage: "Try declaring it as 'sealed class {0}'.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addClassDeclaration(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superclass = node.extendsClause?.superclass;
    final type = superclass?.type;
    if (type is! InterfaceType) {
      return;
    }
    // The state isn't always the last type argument of a custom base class.
    final element = [type, ...type.allSupertypes]
        .where((it) => it.element.name == 'BlocBase' && blocPackages.contains(packageOf(it.element)))
        .firstOrNull
        ?.typeArguments
        .first
        .element;
    final state = superclass?.typeArguments?.arguments.where((it) => it.type?.element == element).firstOrNull;
    if (state != null &&
        element is ClassElement &&
        element.isAbstract &&
        !element.isSealed &&
        packageOf(element) == packageOf(node.declaredFragment?.element)) {
      rule.reportAtNode(state, arguments: [element.name!]);
    }
  }
}
