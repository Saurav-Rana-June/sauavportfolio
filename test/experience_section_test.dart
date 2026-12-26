import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saurav_portfolio/data/models/portfolio/experience.model.dart';
import 'package:saurav_portfolio/presentation/home/widgets/experience_section.dart';

void main() {
  ExperienceModel freelance({String? portfolioUrl}) => ExperienceModel(
    id: '3',
    role: 'Web & App Designer',
    company: 'Freelance',
    period: '2023 — 2024',
    location: '',
    description: 'Test description',
    portfolioUrl: portfolioUrl,
  );

  for (final width in [360.0, 1440.0]) {
    testWidgets('Shows the portfolio link only when set (${width.toInt()}px)', (
      tester,
    ) async {
      tester.view.physicalSize = Size(width, 1600);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      Future<void> show(ExperienceModel experience) => tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(1440, 1024),
          builder: (_, __) => MaterialApp(
            home: Scaffold(
              body: SingleChildScrollView(
                child: ExperienceSection(experiences: [experience]),
              ),
            ),
          ),
        ),
      );

      await show(freelance());
      expect(find.text('Web & App Designer — Freelance'), findsOneWidget);
      expect(find.text('View portfolio'), findsNothing);

      await tester.pumpWidget(const SizedBox());
      await show(freelance(portfolioUrl: 'https://example.com'));
      expect(find.text('View portfolio'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
