import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:apadmi_lints/src/rules/avoid_returning_widgets.dart';
import 'package:apadmi_lints/src/rules/avoid_silent_catch.dart';
import 'package:apadmi_lints/src/rules/emit_after_await_without_is_closed.dart';
import 'package:apadmi_lints/src/rules/icon_button_needs_tooltip.dart';
import 'package:apadmi_lints/src/rules/image_network_needs_builders.dart';
import 'package:apadmi_lints/src/rules/log_error_and_stack.dart';
import 'package:apadmi_lints/src/rules/logger_name_matches_class.dart';
import 'package:apadmi_lints/src/rules/no_exports.dart';
import 'package:apadmi_lints/src/rules/no_flutter_widgets_in_cubit.dart';
import 'package:apadmi_lints/src/rules/no_trailing_comments.dart';
import 'package:apadmi_lints/src/rules/no_wildcard_on_sealed_or_enum.dart';
import 'package:apadmi_lints/src/rules/prefer_list_builder.dart';
import 'package:apadmi_lints/src/rules/sealed_cubit_state.dart';
import 'package:apadmi_lints/src/rules/super_key_last.dart';

final plugin = ApadmiLintsPlugin();

class ApadmiLintsPlugin extends Plugin {
  @override
  String get name => 'apadmi_lints';

  @override
  void register(PluginRegistry registry) {
    registry.registerWarningRule(AvoidReturningWidgets());

    // Lint rules are off until a project enables them, so adding one here doesn't break existing projects.
    [
      AvoidSilentCatch(),
      EmitAfterAwaitWithoutIsClosed(),
      IconButtonNeedsTooltip(),
      ImageNetworkNeedsBuilders(),
      LogErrorAndStack(),
      LoggerNameMatchesClass(),
      NoExports(),
      NoFlutterWidgetsInCubit(),
      NoTrailingComments(),
      NoWildcardOnSealedOrEnum(),
      PreferListBuilder(),
      SealedCubitState(),
      SuperKeyLast(),
    ].forEach(registry.registerLintRule);
  }
}
