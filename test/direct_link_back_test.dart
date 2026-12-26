import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/controllers/global.controller.dart';
import 'package:saurav_portfolio/data/services/portfolio_service.dart';
import 'package:saurav_portfolio/infrastructure/navigation/navigation.dart';
import 'package:saurav_portfolio/presentation/home/home.screen.dart';
import 'package:saurav_portfolio/presentation/project_details/project_details.screen.dart';

/// A project page opened from a direct link has nothing underneath it, so
/// going back must open the home page.
void main() {
  setUp(() => Get.put(GlobalController()));
  tearDown(Get.reset);

  Future<void> openDirectLink(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1440, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    // Real asset I/O must run outside the fake-async test zone.
    await tester.runAsync(PortfolioService.fetchProjects);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 1024),
        builder: (_, __) =>
            GetMaterialApp(initialRoute: '/project/1', getPages: Nav.routes),
      ),
    );
    await tester.pump(); // Project data is already cached.
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(ProjectDetailsScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  }

  Future<void> expectHome(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(ProjectDetailsScreen), findsNothing);
    // Dispose the page and let its delayed timers finish.
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('Back button opens home', (tester) async {
    await openDirectLink(tester);
    await tester.tap(find.text('Back'));
    await expectHome(tester);
  });

  testWidgets('Browser back opens home', (tester) async {
    await openDirectLink(tester);
    await tester.binding.handlePopRoute();
    await expectHome(tester);
  });
}
