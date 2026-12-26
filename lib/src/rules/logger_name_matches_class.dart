import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class LoggerNameMatchesClass extends AnalysisRule {
  LoggerNameMatchesClass()
    : super(
        name: 'logger_name_matches_class',
        description: 'Name a logger after the class that owns it, so its output is easy to find.',
      );

  static const code = LintCode(
    'logger_name_matches_class',
    "The logger name '{0}' doesn't match the class name '{1}'.",
    correctionMessage: "Try renaming the logger to '{1}'.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addFieldDeclaration(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    final owner = node.thisOrAncestorOfType<CompilationUnitMember>();
    final (String className, InterfaceType? type) = switch (owner) {
      ClassDeclaration() => (owner.namePart.typeName.lexeme, owner.declaredFragment?.element.thisType),
      MixinDeclaration() => (owner.name.lexeme, null),
      _ => ('', null),
    };
    if (className.isEmpty) {
      return;
    }
    // A State usually logs under the name of its widget.
    final widgetName = type?.allSupertypes
        .where((supertype) => isOrExtends(supertype, 'State', flutterPackages) && supertype.typeArguments.isNotEmpty)
        .firstOrNull
        ?.typeArguments
        .first
        .element
        ?.name;
    final expected = _public(widgetName ?? className);

    for (final variable in node.fields.variables) {
      final initializer = variable.initializer;
      if (initializer is! InstanceCreationExpression || !createsClass(initializer, 'Logger', loggingPackages)) {
        continue;
      }
      final argument = initializer.argumentList.positional.firstOrNull;
      if (argument is! SimpleStringLiteral) {
        continue;
      }
      final name = argument.value.split('.').last;
      if (_public(name) != expected && _public(name) != _public(className)) {
        rule.reportAtNode(argument, arguments: [argument.value, expected]);
      }
    }
  }

  String _public(String name) => name.startsWith('_') ? name.substring(1) : name;
}
