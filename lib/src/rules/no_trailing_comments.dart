import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

class NoTrailingComments extends AnalysisRule {
  NoTrailingComments()
    : super(name: 'no_trailing_comments', description: 'Put comments on their own line, above the code.');

  static const code = LintCode(
    'no_trailing_comments',
    'This comment is on the same line as code.',
    correctionMessage: 'Try moving the comment to the line above.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) =>
      registry.addCompilationUnit(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  // Comments that are instructions for tools have to stay where they are.
  static final _directive = RegExp(r'^//\s*(ignore|ignore_for_file|coverage|dart format)\b');

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final lines = node.lineInfo;
    int lineOf(int offset) => lines.getLocation(offset).lineNumber;

    for (Token? token = node.beginToken; token != null; token = token.isEof ? null : token.next) {
      final previous = token.previous;
      // Only the first comment before a token can share a line with the code before it.
      final comment = token.precedingComments;
      if (comment == null || previous == null || previous.isEof || previous.offset < 0) {
        continue;
      }
      if (comment.type == TokenType.SINGLE_LINE_COMMENT &&
          lineOf(previous.end) == lineOf(comment.offset) &&
          !_directive.hasMatch(comment.lexeme)) {
        rule.reportAtToken(comment);
      }
    }
  }
}
