import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

class NoExports extends AnalysisRule {
  NoExports() : super(name: 'no_exports', description: 'Import the file that declares the code, without barrel files.');

  static const code = LintCode(
    'no_exports',
    'Exports hide where the code comes from.',
    correctionMessage: 'Try importing the exported file where it is used.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    if (!_isPublicLibrary(context.libraryElement)) {
      registry.addExportDirective(this, _Visitor(this));
    }
  }

  // Packages need exports in the files directly under lib to expose their API.
  bool _isPublicLibrary(LibraryElement? library) {
    final uri = library?.uri;
    return uri != null && uri.isScheme('package') && uri.pathSegments.length == 2;
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitExportDirective(ExportDirective node) => rule.reportAtNode(node);
}
