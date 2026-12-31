import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

/// Packages that provide the Flutter widgets, including the standalone Material and Cupertino packages.
const flutterPackages = {'flutter', 'material_ui', 'cupertino_ui'};

const blocPackages = {'bloc'};

const loggingPackages = {'logging'};

/// The name of the package that declares [element], or null for `dart:` libraries and files outside a package.
String? packageOf(Element? element) {
  final uri = element?.library?.uri;
  return uri != null && uri.isScheme('package') ? uri.pathSegments.first : null;
}

/// Whether the compiler requires every case of [element] to be handled in a switch.
bool isEnumOrSealed(Element? element) => element is EnumElement || element is ClassElement && element.isSealed;

/// Whether [pattern] matches every value, like `_` or `final x`.
bool matchesAll(DartPattern pattern) => switch (pattern) {
  WildcardPattern(:final type) || DeclaredVariablePattern(:final type) => type == null,
  _ => false,
};

/// Whether [element] is exactly the class [name] declared in one of [packages].
bool isExactClass(Element? element, String name, Set<String> packages) =>
    element?.name == name && packages.contains(packageOf(element));

/// Whether [type] is, or is a subtype of, the class [name] declared in one of [packages].
bool isOrExtends(DartType? type, String name, Set<String> packages) {
  if (type is! InterfaceType) {
    return false;
  }
  return [type, ...type.element.allSupertypes].any((it) => isExactClass(it.element, name, packages));
}

/// Whether [node] creates exactly the class [name] from one of [packages].
bool createsClass(InstanceCreationExpression node, String name, Set<String> packages) =>
    isExactClass(node.constructorName.type.element, name, packages);

bool isLogger(DartType? type) => isOrExtends(type, 'Logger', loggingPackages);

/// Reads arguments by their tokens, because the class for named arguments differs between analyzer 12 and 13.
extension ArgumentListExtensions on ArgumentList {
  /// The value of the argument [name], or null if it's missing or a literal `null`.
  Expression? named(String name) {
    for (final AstNode argument in arguments) {
      if (_nameOf(argument) == name) {
        final value = argument.childEntities.whereType<Expression>().lastOrNull;
        return value is NullLiteral ? null : value;
      }
    }
    return null;
  }

  List<Expression> get positional => [
    for (final AstNode argument in arguments)
      if (_nameOf(argument) == null && argument is Expression) argument,
  ];

  String? _nameOf(AstNode argument) {
    final token = argument.beginToken;
    return token.next?.type == TokenType.COLON ? token.lexeme : null;
  }
}
