import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/goals/data/goal_store.dart';
import 'package:nosmoke/features/goals/domain/savings_goal.dart';
import 'package:nosmoke/features/goals/presentation/goal_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final goal = SavingsGoal(
    title: 'Кроссовки',
    target: 50000,
    createdAt: DateTime(2026, 1, 1),
  );

  group('goalStatus', () {
    test('partial progress and days left', () {
      final s = goalStatus(goal, 12500, 2500);
      expect(s.fraction, 0.25);
      expect(s.remaining, 37500);
      expect(s.reached, isFalse);
      expect(s.daysLeft, 15);
    });

    test('days left rounds up', () {
      expect(goalStatus(goal, 0, 3000).daysLeft, 17); // 16.67
    });

    test('reached', () {
      final s = goalStatus(goal, 50000, 2500);
      expect(s.reached, isTrue);
      expect(s.fraction, 1);
      expect(s.remaining, 0);
      expect(s.daysLeft, isNull);
    });

    test('more than the target is capped at 100%', () {
      expect(goalStatus(goal, 90000, 100).fraction, 1);
    });

    test('no daily saving yet -> no forecast', () {
      expect(goalStatus(goal, 100, 0).daysLeft, isNull);
    });

    test('broken target does not divide by zero', () {
      final bad = SavingsGoal(title: 'x', target: 0, createdAt: DateTime(2026));
      expect(() => goalStatus(bad, 10, 1), returnsNormally);
    });
  });

  test('json roundtrip', () {
    final g = SavingsGoal.fromJson(goal.toJson());
    expect(g.title, 'Кроссовки');
    expect(g.target, 50000);
    expect(g.createdAt, DateTime(2026, 1, 1));
  });

  test('json keeps the purchase date and reads old goals without it', () {
    final old = SavingsGoal.fromJson({
      'title': 'Книга',
      'target': 100,
      'createdAt': '2026-01-01T00:00:00.000',
    });
    expect(old.bought, isFalse);
    final b = SavingsGoal.fromJson(
      old.copyWith(boughtAt: DateTime(2026, 3, 1)).toJson(),
    );
    expect(b.boughtAt, DateTime(2026, 3, 1));
  });

  group('wallet', () {
    SavingsGoal g(String t, double target, {int day = 1, DateTime? bought}) =>
        SavingsGoal(
          title: t,
          target: target,
          createdAt: DateTime(2026, 1, day),
          boughtAt: bought,
        );

    test('savings fill goals in order', () {
      final w = buildWallet([g('A', 1000), g('B', 2000, day: 2)], 1500, 100);
      expect(w.statuses[0].reached, isTrue);
      expect(w.statuses[0].collected, 1000);
      expect(w.statuses[1].collected, 500);
      expect(w.statuses[1].fraction, 0.25);
      // Вторая цель ждёт своей очереди: 1500 осталось / 100 в день.
      expect(w.statuses[1].daysLeft, 15);
      expect(w.free, 0);
    });

    test('days left count the whole queue ahead', () {
      final w = buildWallet([g('A', 1000), g('B', 1000, day: 2)], 0, 100);
      expect(w.statuses[0].daysLeft, 10);
      expect(w.statuses[1].daysLeft, 20);
    });

    test('bought goals are spent and leave the queue', () {
      final w = buildWallet(
        [
          g('A', 1000, bought: DateTime(2026, 2, 1)),
          g('C', 300, day: 3, bought: DateTime(2026, 3, 1)),
          g('B', 2000, day: 2),
        ],
        1800,
        0,
      );
      expect(w.active.map((x) => x.title), ['B']);
      expect(w.bought.map((x) => x.title), ['C', 'A']); // новые сверху
      expect(w.spent, 1300);
      expect(w.statuses.single.collected, 500);
      expect(w.statuses.single.daysLeft, isNull); // нет экономии в день
    });

    test('money beyond every goal is free', () {
      final w = buildWallet([g('A', 100)], 250, 10);
      expect(w.free, 150);
    });

    test('spending more than saved never goes negative', () {
      final w = buildWallet(
        [g('A', 1000, bought: DateTime(2026, 2, 1)), g('B', 100, day: 2)],
        200,
        10,
      );
      expect(w.statuses.single.collected, 0);
      expect(w.free, 0);
    });
  });

  test('controller: add, update, buy, reorder, reload, clear', () async {
    final c = GoalController(goalStore());
    await c.load();
    expect(c.goal, isNull);

    final trip = SavingsGoal(
      title: 'Отпуск',
      target: 200000,
      createdAt: DateTime(2026, 2, 1),
    );
    await c.add(goal);
    await c.add(trip);
    expect(c.goal!.title, 'Кроссовки');

    await c.makeFirst(trip);
    expect(c.goal!.title, 'Отпуск');
    await c.update(trip.copyWith(title: 'Море'));
    await c.markBought(goal, DateTime(2026, 3, 1));

    final c2 = GoalController(goalStore());
    await c2.load();
    expect(c2.goals.map((x) => x.title), ['Море', 'Кроссовки']);
    expect(c2.active.map((x) => x.title), ['Море']);
    expect(c2.goals.last.bought, isTrue);

    await c2.remove(c2.goal!);
    expect(c2.goal, isNull);
    await c.clear();
    final c3 = GoalController(goalStore());
    await c3.load();
    expect(c3.goals, isEmpty);
  });
}
