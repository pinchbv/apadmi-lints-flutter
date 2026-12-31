import 'package:apadmi_lints/src/rules/image_network_needs_builders.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../rule_test_support.dart';

void main() {
  defineReflectiveSuite(() => defineReflectiveTests(ImageNetworkNeedsBuildersTest));
}

@reflectiveTest
class ImageNetworkNeedsBuildersTest extends ApadmiRuleTest {
  @override
  void setUp() {
    rule = ImageNetworkNeedsBuilders();
    super.setUp();
  }

  Future<void> test_missingBoth() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!Image.network!]('url');
''');

  Future<void> test_missingError() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!Image.network!]('url', loadingBuilder: 1);
''');

  Future<void> test_complete_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Image.network('url', loadingBuilder: 1, errorBuilder: 1);
''');

  Future<void> test_asset_noLint() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => Image.asset('a');
''');

  Future<void> test_nullBuilders() => check(r'''
import 'package:flutter/widgets.dart';

Widget f() => [!Image.network!]('a', loadingBuilder: null, errorBuilder: null);
''');
}
