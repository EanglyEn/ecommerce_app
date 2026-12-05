import 'package:ecommerce_app/core/layout/app_layout.dart';
import 'package:ecommerce_app/core/navigation/main_shell.dart';
import 'package:ecommerce_app/core/navigation/shell_navigation.dart';
import 'package:ecommerce_app/core/router/app_router.dart';
import 'package:ecommerce_app/web/shell/web_top_bar.dart';
import 'package:ecommerce_app/web/explore/explore_gallery.dart';
import 'package:ecommerce_app/core/storage/preferences_provider.dart';
import 'package:ecommerce_app/web/widgets/site_footer.dart';
import 'package:ecommerce_app/features/product/provider/product_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/test_catalog.dart';

void main() {
  tearDown(() => AppLayout.debugWebOverride = null);

  Future<ProviderContainer> pumpShell(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      preferencesProvider.overrideWithValue(prefs),
      testCatalogOverride,
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
          home: MainShell(), onGenerateRoute: AppRouter.onGenerateRoute),
    ));
    await tester.pump();
    await tester.pump();
    return container;
  }

  Scaffold shell(WidgetTester tester) =>
      tester.widget<Scaffold>(find.byType(Scaffold).first);

  testWidgets('wide web windows use the website top bar and footer',
      (tester) async {
    AppLayout.debugWebOverride = true;
    final container = await pumpShell(tester, const Size(1280, 900));

    expect(find.byType(WebTopBar), findsOneWidget);
    expect(shell(tester).bottomNavigationBar, isNull);
    expect(find.text('Explore'), findsWidgets);

    await tester.scrollUntilVisible(find.byType(SiteFooter), 600,
        scrollable: find.byType(Scrollable).first);
    expect(find.byType(SiteFooter), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Footwear'));
    await tester.pump();
    expect(container.read(selectedCategoryProvider), 'Footwear');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('narrow web windows keep the phone bottom bar', (tester) async {
    AppLayout.debugWebOverride = true;
    await pumpShell(tester, const Size(390, 844));

    expect(find.byType(WebTopBar), findsNothing);
    expect(shell(tester).bottomNavigationBar, isNotNull);
    expect(find.byType(SiteFooter), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('the native desktop app keeps its sidebar', (tester) async {
    AppLayout.debugWebOverride = false;
    await pumpShell(tester, const Size(1280, 900));

    expect(find.byType(WebTopBar), findsNothing);
    expect(shell(tester).bottomNavigationBar, isNull);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('explore on wide web is a gallery that links into categories',
      (tester) async {
    AppLayout.debugWebOverride = true;
    final container = await pumpShell(tester, const Size(1280, 1400));
    container.read(shellTabProvider.notifier).state = 1;
    await tester.pump();

    expect(find.byType(ExploreGallery), findsOneWidget);
    expect(find.byType(PageView), findsNothing);
    expect(find.text('Trending now'), findsOneWidget);
    expect(find.text('Shop by category'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(RegExp(r'^Footwear, \d+ items$')));
    await tester.pump();
    expect(container.read(shellTabProvider), 0);
    expect(container.read(selectedCategoryProvider), 'Footwear');

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('explore on phones keeps the swipe feed', (tester) async {
    AppLayout.debugWebOverride = true;
    final container = await pumpShell(tester, const Size(390, 844));
    container.read(shellTabProvider.notifier).state = 1;
    await tester.pump();

    expect(find.byType(ExploreGallery), findsNothing);
    expect(find.byType(PageView), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
