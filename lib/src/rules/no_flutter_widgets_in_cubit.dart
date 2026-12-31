import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class NoFlutterWidgetsInCubit extends AnalysisRule {
  NoFlutterWidgetsInCubit()
    : super(
        name: 'no_flutter_widgets_in_cubit',
        description: 'Keep cubits and blocs free of widgets, so the presentation logic is independent of the UI.',
      );

  static const code = LintCode(
    'no_flutter_widgets_in_cubit',
    "A cubit or bloc shouldn't depend on Flutter widgets.",
    correctionMessage: 'Try moving the code that needs widgets or a BuildContext to the UI.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (context.isInLibDir) {
      registry.addCompilationUnit(this, _Visitor(this));
    }
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final classes = [
      for (final declaration in node.declarations)
        if (declaration is ClassDeclaration)
          declaration.declaredFragment!.element.thisType
        else if (declaration is MixinDeclaration)
          declaration.declaredFragment!.element.thisType,
    ];
    final hasCubit = classes.any((it) => !it.element.isPrivate && isOrExtends(it, 'BlocBase', blocPackages));
    if (!hasCubit || classes.any((it) => isOrExtends(it, 'Widget', flutterPackages))) {
      return;
    }
    for (final import in node.directives.whereType<ImportDirective>()) {
      if (_isWidgetLibrary(import.uri.stringValue ?? '')) {
        rule.reportAtNode(import.uri);
      }
    }
  }

  bool _isWidgetLibrary(String uri) =>
      const {
        'package:flutter/widgets.dart',
        'package:flutter/material.dart',
        'package:flutter/cupertino.dart',
      }.contains(uri) ||
      uri.startsWith('package:material_ui/') ||
      uri.startsWith('package:cupertino_ui/');
}
