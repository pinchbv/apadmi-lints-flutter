import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:apadmi_lints/src/utils.dart';

class EmitAfterAwaitWithoutIsClosed extends AnalysisRule {
  EmitAfterAwaitWithoutIsClosed()
    : super(
        name: 'emit_after_await_without_is_closed',
        description: 'Check isClosed before emitting after an await, since emitting on a closed cubit throws.',
      );

  static const code = LintCode(
    'emit_after_await_without_is_closed',
    "'emit' is called after an 'await' without checking 'isClosed'.",
    correctionMessage: "Try adding 'if (isClosed) return;' after the 'await'.",
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(RuleVisitorRegistry registry, RuleContext context) {
    final visitor = _Visitor(this);
    registry
      ..addMethodDeclaration(this, visitor)
      ..addConstructorDeclaration(this, visitor)
      ..addFunctionExpression(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitMethodDeclaration(MethodDeclaration node) => _check(node.body);

  @override
  void visitConstructorDeclaration(ConstructorDeclaration node) => _check(node.body);

  // Closures run on their own time, so each one is analyzed separately.
  @override
  void visitFunctionExpression(FunctionExpression node) => _check(node.body);

  void _check(FunctionBody body) {
    if (body.isAsynchronous) {
      final flow = _Flow()..run(body);
      flow.unsafeEmits.forEach(rule.reportAtNode);
    }
  }
}

typedef _Jump = (AstNode? target, {bool isBreak});

/// Follows the control flow of a function body, tracking whether the cubit may have been closed.
///
/// The state is true when an `await` happened since the last `isClosed` check, false when it's safe to emit, and null
/// when the code can't be reached.
class _Flow {
  final Set<SimpleIdentifier> unsafeEmits = {};

  /// The states of the jumps to each enclosing statement or switch case.
  Map<_Jump, Set<bool>> _jumps = {};

  void run(FunctionBody body) => _visitChildren(body, false);

  bool? _join(Iterable<bool?> states) {
    final reachable = states.nonNulls;
    return reachable.isEmpty ? null : reachable.any((state) => state);
  }

  bool? _visitChildren(AstNode node, bool? state) {
    var current = state;
    for (final child in node.childEntities) {
      if (child is AstNode) {
        current = _visit(child, current);
      }
    }
    return current;
  }

  bool? _visit(AstNode? node, bool? state) {
    if (node == null || state == null) {
      return state;
    }
    switch (node) {
      case FunctionExpression():
        return state;
      case AwaitExpression():
        return _visitChildren(node, state) == null ? null : true;
      case MethodInvocation():
        final after = _visitChildren(node, state);
        if (after == true && _isEmit(node)) {
          unsafeEmits.add(node.methodName);
          // Report only the first emit: if it succeeds, the cubit is still open.
          return false;
        }
        return after;
      case ReturnStatement() || ThrowExpression() || RethrowExpression():
        _visitChildren(node, state);
        return null;
      case BreakStatement():
        _jumps[(_unlabeled(node.target), isBreak: true)]?.add(state);
        return null;
      case ContinueStatement():
        _jumps[(_unlabeled(node.target), isBreak: false)]?.add(state);
        return null;
      case LabeledStatement():
        final jump = (_unlabeled(node), isBreak: true);
        final breaks = _jumps[jump] = {};
        final end = _visit(node.statement, state);
        _jumps.remove(jump);
        return _join([end, ...breaks]);
      case IfStatement():
        return _if(node.expression, node.caseClause, node.thenStatement, node.elseStatement, state);
      case IfElement():
        return _if(node.expression, node.caseClause, node.thenElement, node.elseElement, state);
      case ConditionalExpression():
        final condition = _visit(node.condition, state);
        return _join([
          _visit(node.thenExpression, _refine(node.condition, condition, result: true)),
          _visit(node.elseExpression, _refine(node.condition, condition, result: false)),
        ]);
      case BinaryExpression(operator: Token(type: TokenType.AMPERSAND_AMPERSAND || TokenType.BAR_BAR)):
        final left = _visit(node.leftOperand, state);
        final isAnd = node.operator.type == TokenType.AMPERSAND_AMPERSAND;
        return _join([left, _visit(node.rightOperand, _refine(node.leftOperand, left, result: isAnd))]);
      case WhileStatement():
        return _loop(node, state, condition: node.condition, body: node.body);
      case DoStatement():
        return _loop(node, state, condition: node.condition, body: node.body, conditionFirst: false);
      case ForStatement():
        return _for(node, node.forLoopParts, node.body, state, isAsync: node.awaitKeyword != null);
      case ForElement():
        return _for(node, node.forLoopParts, node.body, state, isAsync: node.awaitKeyword != null);
      case TryStatement():
        return _try(node, state);
      case SwitchStatement():
        return _switchStatement(node, state);
      case SwitchExpression():
        return _switchExpression(node, state);
      default:
        return _visitChildren(node, state);
    }
  }

  bool? _if(Expression expression, CaseClause? caseClause, AstNode thenNode, AstNode? elseNode, bool? state) {
    final value = _visit(expression, state);
    if (caseClause == null) {
      return _join([
        _visit(thenNode, _refine(expression, value, result: true)),
        _visit(elseNode, _refine(expression, value, result: false)),
      ]);
    }
    final pattern = caseClause.guardedPattern;
    return _join([
      _visit(thenNode, _guard(pattern.whenClause, value)),
      _visit(elseNode, _afterNoMatch(pattern, value)),
    ]);
  }

  /// The state when [node] didn't match, which is null if it always matches.
  bool? _afterNoMatch(GuardedPattern node, bool? state) {
    final guard = node.whenClause?.expression;
    // The guard only runs when the pattern matches, so a failed match skips its check.
    return _join([
      if (!_matchesAll(node.pattern)) state,
      if (guard != null) _refine(guard, _visit(guard, state), result: false),
    ]);
  }

  bool? _guard(WhenClause? clause, bool? state) =>
      clause == null ? state : _refine(clause.expression, _visit(clause.expression, state), result: true);

  bool? _switchExpression(SwitchExpression node, bool? state) {
    var value = _visit(node.expression, state);
    final ends = <bool?>[];
    for (final member in node.cases) {
      ends.add(_visit(member.expression, _guard(member.guardedPattern.whenClause, value)));
      value = _afterNoMatch(member.guardedPattern, value);
    }
    return _join(ends);
  }

  bool? _switchStatement(SwitchStatement node, bool? state) {
    final value = _visit(node.expression, state);
    final breaks = _jumps[(node, isBreak: true)] = {};
    final continues = {for (final member in node.members) member: _jumps[(member, isBreak: false)] = {}};
    int countContinues() => continues.values.fold(0, (count, states) => count + states.length);

    bool? end;
    int known;
    // A `continue` can jump back to an earlier case, which then has to be checked again.
    do {
      known = countContinues();
      end = _cases(node, value, continues);
    } while (countContinues() > known);

    _jumps.remove((node, isBreak: true));
    for (final member in node.members) {
      _jumps.remove((member, isBreak: false));
    }
    return _join([end, ...breaks]);
  }

  bool? _cases(SwitchStatement node, bool? state, Map<SwitchMember, Set<bool>> continues) {
    var value = state;
    final ends = <bool?>[];
    // Labels that share a body are separate members, where only the last one has statements.
    var pending = <bool?>[];
    var hasDefault = false;
    for (final member in node.members) {
      hasDefault = hasDefault || member is SwitchDefault;
      if (member is SwitchPatternCase) {
        pending.add(_guard(member.guardedPattern.whenClause, value));
        value = _afterNoMatch(member.guardedPattern, value);
      } else {
        pending.add(value);
      }
      pending.addAll(continues[member]!);
      if (member.statements.isEmpty) {
        continue;
      }
      ends.add(_statements(member.statements, _join(pending)));
      pending = [];
    }
    return _join([...ends, ...pending, if (!hasDefault && !_isExhaustive(node)) value]);
  }

  bool _isExhaustive(SwitchStatement node) {
    final type = node.expression.staticType;
    return type != null && (type.isDartCoreBool || isEnumOrSealed(type.element));
  }

  bool _matchesAll(DartPattern pattern) => switch (pattern) {
    WildcardPattern(:final type) || DeclaredVariablePattern(:final type) => type == null,
    _ => false,
  };

  AstNode? _unlabeled(AstNode? node) => node is LabeledStatement ? _unlabeled(node.statement) : node;

  bool? _statements(Iterable<Statement> statements, bool? state) =>
      statements.fold(state, (current, statement) => _visit(statement, current));

  bool? _try(TryStatement node, bool? state) {
    final outerJumps = _jumps;
    _jumps = {for (final jump in outerJumps.keys) jump: {}};
    final body = _visit(node.body, state);
    // The error can come from any point in the body, including right after an await.
    final afterError = state == true || _hasAwait(node.body);
    final end = _join([body, for (final clause in node.catchClauses) _visit(clause.body, afterError)]);
    final finallyBlock = node.finallyBlock;
    final jumps = _jumps;
    _jumps = outerJumps;
    // Jumps out of the try statement run the finally block first.
    for (final MapEntry(key: jump, value: states) in jumps.entries) {
      _jumps[jump]!.addAll(states.map((it) => _visit(finallyBlock, it)).nonNulls);
    }
    if (finallyBlock == null) {
      return end;
    }
    final afterFinally = _visit(
      finallyBlock,
      afterError || end == true || node.catchClauses.any((clause) => _hasAwait(clause.body)),
    );
    if (end == null || afterFinally == null) {
      return null;
    }
    // Without a check or await in the finally block, the state of the normal path is kept.
    return _visit(finallyBlock, end);
  }

  bool? _for(AstNode node, ForLoopParts parts, AstNode body, bool? state, {required bool isAsync}) {
    switch (parts) {
      case ForEachParts():
        return _loop(node, _visit(parts.iterable, state), body: body, isAsync: isAsync);
      case ForParts():
        final initial = switch (parts) {
          ForPartsWithDeclarations() => _visit(parts.variables, state),
          ForPartsWithExpression() => _visit(parts.initialization, state),
          ForPartsWithPattern() => _visit(parts.variables, state),
        };
        return _loop(node, initial, condition: parts.condition, body: body, updaters: parts.updaters);
    }
  }

  bool? _loop(
    AstNode node,
    bool? state, {
    required AstNode body,
    Expression? condition,
    Iterable<Expression> updaters = const [],
    bool conditionFirst = true,
    bool isAsync = false,
  }) {
    final endless = _isEndless(node, condition);
    var entry = state;
    bool? exit;
    // The second pass covers the state left behind by a previous iteration.
    for (var pass = 0; pass < 2; pass++) {
      final breaks = _jumps[(node, isBreak: true)] = {};
      final continues = _jumps[(node, isBreak: false)] = {};

      var current = isAsync && entry != null ? true : entry;
      final exits = <bool?>[];
      if (conditionFirst) {
        final checked = _visit(condition, current);
        if (!endless) {
          exits.add(condition == null ? checked : _refine(condition, checked, result: false));
        }
        current = condition == null ? checked : _refine(condition, checked, result: true);
      }
      current = _join([_visit(body, current), ...continues]);
      for (final updater in updaters) {
        current = _visit(updater, current);
      }
      if (!conditionFirst && condition != null) {
        final checked = _visit(condition, current);
        if (!endless) {
          exits.add(_refine(condition, checked, result: false));
        }
        current = _refine(condition, checked, result: true);
      }

      _jumps
        ..remove((node, isBreak: true))
        ..remove((node, isBreak: false));
      exit = _join([...exits, ...breaks]);
      entry = _join([entry, current]);
    }
    return exit;
  }

  /// Whether the loop can only be left by a jump.
  bool _isEndless(AstNode loop, Expression? condition) => switch (loop) {
    ForStatement(forLoopParts: ForParts()) || ForElement(forLoopParts: ForParts()) when condition == null => true,
    _ => condition is BooleanLiteral && condition.value,
  };

  /// The state after [condition] evaluated to [result], which is safe if that proves the cubit is still open.
  bool? _refine(Expression condition, bool? state, {required bool result}) =>
      state != null && _provesOpen(condition, result: result) ? false : state;

  bool _provesOpen(Expression condition, {required bool result}) {
    switch (condition) {
      case ParenthesizedExpression():
        return _provesOpen(condition.expression, result: result);
      case PrefixExpression(operator: Token(type: TokenType.BANG)):
        return _provesOpen(condition.operand, result: !result);
      case BinaryExpression(operator: Token(type: TokenType.AMPERSAND_AMPERSAND)):
        return _provesByOperands(condition, result: result, either: result);
      case BinaryExpression(operator: Token(type: TokenType.BAR_BAR)):
        return _provesByOperands(condition, result: result, either: !result);
      case SimpleIdentifier():
        return condition.name == 'isClosed' && !result;
      case PropertyAccess(target: ThisExpression()):
        return condition.propertyName.name == 'isClosed' && !result;
      default:
        return false;
    }
  }

  bool _provesByOperands(BinaryExpression node, {required bool result, required bool either}) {
    final left = _provesOpen(node.leftOperand, result: result);
    final right = _provesOpen(node.rightOperand, result: result);
    // An await in the right operand happens after the check in the left one.
    final leftHolds = left && !_hasAwait(node.rightOperand);
    return either ? leftHolds || right : leftHolds && right;
  }

  bool _hasAwait(AstNode node) {
    final finder = _AwaitFinder();
    node.accept(finder);
    return finder.found;
  }

  bool _isEmit(MethodInvocation node) {
    final target = node.realTarget;
    if (node.methodName.name != 'emit' || target is! ThisExpression? && target is! SuperExpression) {
      return false;
    }
    final element = node.methodName.element;
    // An override of emit can do the check itself, and the emitter of a Bloc event handler isn't a method.
    return blocPackages.contains(packageOf(element));
  }
}

class _AwaitFinder extends RecursiveAstVisitor<void> {
  bool found = false;

  @override
  void visitAwaitExpression(AwaitExpression node) => found = true;

  @override
  void visitForStatement(ForStatement node) {
    found = found || node.awaitKeyword != null;
    super.visitForStatement(node);
  }

  @override
  void visitForElement(ForElement node) {
    found = found || node.awaitKeyword != null;
    super.visitForElement(node);
  }

  @override
  void visitFunctionExpression(FunctionExpression node) {}
}
