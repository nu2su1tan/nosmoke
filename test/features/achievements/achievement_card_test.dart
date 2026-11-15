import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/core/theme/app_theme.dart';
import 'package:nosmoke/features/achievements/domain/achievements.dart';
import 'package:nosmoke/features/achievements/presentation/achievement_card.dart';

void main() {
  const a = Achievement(
    id: 'streak_7',
    kind: AchievementKind.streak,
    value: 7,
    title: 'Побег',
    description: '7 дней без сигарет',
    unlocked: true,
  );

  testWidgets('every achievement card renders, locked or not', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.light),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                for (final x in computeAchievementsForTest(false))
                  SizedBox(
                    width: 180,
                    height: 280,
                    child: AchievementCard(a: x),
                  ),
                for (final x in computeAchievementsForTest(true))
                  SizedBox(
                    width: 180,
                    height: 280,
                    child: AchievementCard(a: x),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('popup shows title and closes with the button', (tester) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(Brightness.dark),
        home: Builder(
          builder: (c) {
            ctx = c;
            return const SizedBox();
          },
        ),
      ),
    );
    showAchievementPopup(ctx, a);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('achievement-popup')), findsOneWidget);
    expect(find.text('Побег'), findsOneWidget);
    await tester.tap(find.text('Круто!'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byKey(const Key('achievement-popup')), findsNothing);
  });
}

List<Achievement> computeAchievementsForTest(bool unlocked) => [
  for (final v in [1, 3, 7, 14, 30, 100, 365])
    Achievement(
      id: 'streak_$v',
      kind: AchievementKind.streak,
      value: v,
      title: '$v дн.',
      description: '',
      unlocked: unlocked,
    ),
  for (final v in [100, 500, 1000])
    Achievement(
      id: 'cigs_$v',
      kind: AchievementKind.cigarettes,
      value: v,
      title: '$v сиг.',
      description: '',
      unlocked: unlocked,
    ),
];
