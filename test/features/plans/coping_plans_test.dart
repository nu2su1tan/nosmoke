import 'package:flutter_test/flutter_test.dart';
import 'package:nosmoke/features/diary/domain/diary_insights.dart';
import 'package:nosmoke/features/notifications/domain/reminder.dart';
import 'package:nosmoke/features/plans/data/plans_store.dart';
import 'package:nosmoke/features/plans/domain/coping_plan.dart';
import 'package:nosmoke/features/plans/presentation/plans_controller.dart';
import 'package:nosmoke/features/profile/domain/profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fakes.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('one plan per trigger, sorted, saved and loaded back', () async {
    final c = PlansController(plansStore());
    await c.load();
    await c.set(Trigger.alcohol, 'Вода');
    await c.set(Trigger.coffee, 'Прогулка');
    await c.set(Trigger.alcohol, '  Позвоню Асель  ');
    expect(c.plans.map((p) => '${p.trigger.name}:${p.action}'), [
      'coffee:Прогулка',
      'alcohol:Позвоню Асель',
    ]);

    final again = PlansController(plansStore());
    await again.load();
    expect(again.forTrigger(Trigger.alcohol)!.action, 'Позвоню Асель');
    expect(again.forTrigger(Trigger.stress), isNull);
  });

  test('an empty action or remove deletes the plan', () async {
    final c = PlansController(plansStore());
    await c.set(Trigger.coffee, 'Вода');
    await c.set(Trigger.stress, 'Дыхание');
    await c.set(Trigger.coffee, '   ');
    await c.remove(Trigger.stress);
    expect(c.plans, isEmpty);
  });

  test('inline action keeps names but lowercases the first letter', () {
    const ready = CopingPlan(trigger: Trigger.coffee, action: 'Вода');
    const own = CopingPlan(trigger: Trigger.stress, action: 'Позвоню Асель');
    expect(ready.actionInline, 'вода');
    expect(own.actionInline, 'позвоню Асель');
    expect(planFor([ready, own], Trigger.stress), own);
    expect(planFor([ready], null), isNull);
  });

  test('risk text names the plan instead of the last helper', () {
    const i = DiaryInsights(
      topTrigger: Trigger.coffee,
      peakHour: 9,
      topHelper: 'Жвачка',
      total: 5,
    );
    expect(riskBody(i), contains('жвачка'));
    final withPlan = riskBody(i, plan: 'выйду на улицу');
    expect(withPlan, contains('Твой план: выйду на улицу.'));
    expect(withPlan, isNot(contains('жвачка')));
  });

  test('the risky-hour reminder uses the plan for the top trigger', () {
    const i = DiaryInsights(topTrigger: Trigger.coffee, peakHour: 9, total: 5);
    String peakBody(List<CopingPlan> plans) => planReminders(
      makeProfile(),
      i,
      plans: plans,
    ).firstWhere((r) => r.id == peakReminderId).body;

    expect(
      peakBody(const [CopingPlan(trigger: Trigger.coffee, action: 'Прогулка')]),
      contains('Твой план: прогулка.'),
    );
    // План для другого триггера не подставляется.
    expect(
      peakBody(const [CopingPlan(trigger: Trigger.stress, action: 'Вода')]),
      isNot(contains('Твой план')),
    );
  });
}
