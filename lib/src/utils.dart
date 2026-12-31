import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

/// Whether the compiler requires every case of [element] to be handled in a switch.
bool isEnumOrSealed(Element? element) => element is EnumElement || element is ClassElement && element.isSealed;

/// Whether [pattern] matches every value, like `_` or `final x`.
bool matchesAll(DartPattern pattern) => switch (pattern) {
  WildcardPattern(:final type) || DeclaredVariablePattern(:final type) => type == null,
  _ => false,
};
