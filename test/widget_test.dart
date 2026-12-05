import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/controllers/global.controller.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/data/services/portfolio_service.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/presentation/home/home.screen.dart';
import 'package:saurav_portfolio/presentation/home/widgets/projects_section.dart';

void main() {
  setUp(() {
    Get.testMode = true;
    Get.put(GlobalController());
    final controller = Get.put(HomeController());
    controller.globalController.setProfile(
      ProfileModel(
        name: 'Saurav Rana',
        title: 'Flutter Developer',
        bio: 'Test bio',
        email: 'sauravsevenjune@gmail.com',
        location: 'India',
        skills: const ['Flutter'],
      ),
    );
    controller.isLoading.value = false;
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('Home screen renders portfolio sections', (tester) async {
    tester.view.physicalSize = const Size(1440, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 900),
        builder: (_, __) => const GetMaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    expect(find.text('ABOUT ME'), findsOneWidget);
    expect(find.text('Saurav Rana'), findsWidgets);
  });

  testWidgets('Hero transition executes smoothly on initial data load', (
    tester,
  ) async {
    final controller = Get.find<HomeController>();
    controller.isLoading.value = true;
    controller.isHeroLogoDocked.value = false;

    tester.view.physicalSize = const Size(1440, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 900),
        builder: (_, __) => const GetMaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    // Verify initial loader is rendered
    expect(find.byKey(const ValueKey('active_loader')), findsOneWidget);

    // Simulate data finished loading
    controller.isLoading.value = false;
    await tester.pump(); // Triggers postFrameCallback
    await tester.pump(const Duration(milliseconds: 100)); // Start flight

    // Advance animation to completion
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump(const Duration(milliseconds: 100));

    expect(controller.isHeroLogoDocked.value, isTrue);
    expect(find.text('Saurav Rana'), findsWidgets);

    // Let the hero's delayed auto-flip timer fire before the test ends.
    await tester.pump(const Duration(seconds: 2));
  });

  for (final width in [360.0, 600.0, 768.0, 1280.0]) {
    testWidgets(
      'Projects section renders without overflow at viewport width ${width.toInt()}px',
      (tester) async {
        final projects = await PortfolioService.fetchProjects();

        tester.view.physicalSize = Size(width, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          ScreenUtilInit(
            designSize: const Size(1440, 900),
            builder: (_, __) => GetMaterialApp(
              home: Scaffold(
                body: SingleChildScrollView(
                  child: ProjectsSection(projects: projects),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(find.text('My Work'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
}
