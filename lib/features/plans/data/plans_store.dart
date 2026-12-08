import '../../../core/storage/json_list_store.dart';
import '../domain/coping_plan.dart';

JsonListStore<CopingPlan> plansStore() => JsonListStore<CopingPlan>(
  key: 'plans_v1',
  fromJson: CopingPlan.fromJson,
  toJson: (p) => p.toJson(),
);
