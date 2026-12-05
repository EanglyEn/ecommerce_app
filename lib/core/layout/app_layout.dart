import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

enum ShellLayout { bottomBar, sidebar, topBar }

class AppLayout {
  static bool? debugWebOverride;

  static bool get isWeb => debugWebOverride ?? kIsWeb;

  static ShellLayout of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (isWeb && width >= 740) return ShellLayout.topBar;
    if (width >= 1024) return ShellLayout.sidebar;
    return ShellLayout.bottomBar;
  }

  static bool hasNavigationChrome(BuildContext context) =>
      of(context) != ShellLayout.bottomBar;

  const AppLayout._();
}
