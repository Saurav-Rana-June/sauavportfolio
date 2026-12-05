import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/controllers/global.controller.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/data/services/portfolio_service.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/presentation/home/home.screen.dart';
import 'package:saurav_portfolio/presentation/home/widgets/hero_section.dart';
import 'package:saurav_portfolio/presentation/home/widgets/projects_section.dart';
import 'package:saurav_portfolio/widgets/animations/animated_typing_text.dart';
import 'package:saurav_portfolio/widgets/portfolio/project_card.dart';

/// Regression tests for the animation lifecycle: entrance and flip animations
/// must animate their content in place, never unmount and re-inflate it.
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
        email: 'test@example.com',
        location: 'India',
        skills: const ['Flutter'],
      ),
    );
    controller.isLoading.value = false;
  });

  tearDown(Get.reset);

  void useDesktopView(WidgetTester tester) {
    tester.view.physicalSize = const Size(1440, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  testWidgets('ScrollReveal reveals its child without remounting it', (
    tester,
  ) async {
    _Probe.initCount = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(children: const [ScrollReveal(child: _Probe())]),
        ),
      ),
    );
    final before = tester.state(find.byType(_Probe));

    await tester.pump(); // Post-frame visibility check starts the reveal.
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pump(const Duration(milliseconds: 500)); // Completed.

    expect(_Probe.initCount, 1);
    expect(identical(tester.state(find.byType(_Probe)), before), isTrue);
    final fade = tester.widget<FadeTransition>(
      find.ancestor(
        of: find.byType(_Probe),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fade.opacity.value, 1.0);
  });

  testWidgets('Project cards keep their state when the entrance finishes', (
    tester,
  ) async {
    useDesktopView(tester);
    // Real asset I/O must run outside the fake-async test zone.
    final projects = (await tester.runAsync(PortfolioService.fetchProjects))!;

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
    await tester.pump(const Duration(milliseconds: 50)); // Mid-entrance.
    final before = tester.state(find.byType(ProjectCard).first);

    await tester.pump(const Duration(seconds: 3)); // All entrances done.

    expect(
      identical(tester.state(find.byType(ProjectCard).first), before),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('Flipping the hero card keeps both faces mounted', (
    tester,
  ) async {
    useDesktopView(tester);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(1440, 900),
        builder: (_, __) => const GetMaterialApp(home: HomeScreen()),
      ),
    );
    await tester.pump();

    final typing = tester.state(
      find.byType(AnimatedTypingText, skipOffstage: false),
    );
    // A stateful widget on the back face. (The signature illustration itself
    // is intentionally re-created on each flip to replay its draw-in.)
    final backButton = find
        .ancestor(
          of: find.text('FLIP TO FRONT', skipOffstage: false),
          matching: find.byWidgetPredicate((w) => w is StatefulWidget),
          matchRoot: false,
        )
        .first;
    final backFace = tester.state(backButton);

    await tester.tap(find.text('FLIP TO SIGNATURE'));
    await tester.pump(const Duration(milliseconds: 200)); // Front half.
    await tester.pump(const Duration(milliseconds: 300)); // Back half.
    await tester.pump(const Duration(milliseconds: 400)); // Settled on back.
    expect(find.text('FLIP TO FRONT'), findsOneWidget);

    await tester.tap(find.text('FLIP TO FRONT'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      identical(
        tester.state(find.byType(AnimatedTypingText, skipOffstage: false)),
        typing,
      ),
      isTrue,
    );
    expect(identical(tester.state(backButton), backFace), isTrue);
    expect(
      find.byType(FuturisticIllustration, skipOffstage: false),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}

class _Probe extends StatefulWidget {
  const _Probe();

  static int initCount = 0;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    _Probe.initCount++;
  }

  @override
  Widget build(BuildContext context) =>
      const SizedBox(height: 100, child: Text('probe'));
}
