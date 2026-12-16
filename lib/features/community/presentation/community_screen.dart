import 'package:flutter/cupertino.dart';

import '../../../app/features.dart';
import '../../../app/session.dart';
import '../../../core/ui/app_segmented.dart';
import '../../../core/ui/large_title_page.dart';
import '../../achievements/presentation/rewards_view.dart';
import 'feed_tab.dart';
import 'support_tab.dart';
import '../../../l10n/tr.dart';

/// Без сервера — вкладка «Награды» (достижения и челленджи). С сервером —
/// «Сообщество» из трёх разделов: награды, лента и поддержка близких.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key, required this.session});

  final Session session;

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final s = widget.session;
    return LargeTitlePage(
      title: communityEnabled ? tr.cmTitle : tr.cmTabChallenges,
      slivers: [
        if (communityEnabled)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: AppSegmented(
                labels: [tr.cmTabChallenges, tr.cmTabFeed, tr.cmTabSupport],
                index: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
          ),
        SliverToBoxAdapter(
          child: switch (communityEnabled ? _tab : 0) {
            0 => RewardsView(session: s),
            1 => FeedTab(feed: s.feed, account: s.account),
            _ => SupportTab(session: s),
          },
        ),
      ],
    );
  }
}
