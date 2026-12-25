import 'package:flutter/cupertino.dart';

import '../../../app/session.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../l10n/tr.dart';
import 'rewards_view.dart';

/// Вкладка «Награды»: достижения и челленджи.
class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    return LargeTitlePage(
      title: tr.cmTabChallenges,
      slivers: [SliverToBoxAdapter(child: RewardsView(session: session))],
    );
  }
}
