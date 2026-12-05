import 'dart:async';

import 'package:ecommerce_app/core/widgets/skeleton.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  Skeleton.animate = false;
  await testMain();
}
