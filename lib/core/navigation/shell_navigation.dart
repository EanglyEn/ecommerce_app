import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final shellTabProvider = StateProvider<int>((ref) => 0);

class ShellTab {
  static const home = 0;
  static const explore = 1;
  static const cart = 2;
  static const account = 3;

  const ShellTab._();
}

void goToTab(BuildContext context, WidgetRef ref, int tab) {
  ref.read(shellTabProvider.notifier).state = tab;
  Navigator.of(context).popUntil((route) => route.isFirst);
}

void goShopping(BuildContext context, WidgetRef ref) =>
    goToTab(context, ref, ShellTab.home);
