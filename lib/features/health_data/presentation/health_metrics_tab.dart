import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';

import '../../../app/session.dart';
import '../../../core/ui/app_banner.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../plan/domain/entitlements.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../data/health_source.dart';
import '../../../l10n/tr.dart';

/// Вкладка «Показатели»: реальные изменения пульса покоя и активности.
class HealthMetricsTab extends StatelessWidget {
  const HealthMetricsTab({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final s = session;
    final t = context.type;
    return ListenableBuilder(
      listenable: Listenable.merge([s.healthData, s.plan]),
      builder: (context, _) {
        final h = s.healthData;
        if (!s.plan.can(PremiumFeature.healthMetrics)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBanner(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 0),
                title: tr.hdPlusTitle,
                body: tr.hdPlusBody,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: AppButton(
                  label: tr.learnMore,
                  style: AppButtonStyle.outlined,
                  compact: true,
                  expand: false,
                  onPressed: () => requirePremium(
                    context,
                    s.plan,
                    PremiumFeature.healthMetrics,
                  ),
                ),
              ),
            ],
          );
        }
        if (!h.connected) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tr.hdRealTitle, style: t.headline),
                const SizedBox(height: 8),
                Text(tr.hdRealBody, style: t.callout),
                if (h.access == HealthAccess.denied) ...[
                  const SizedBox(height: 12),
                  Text(
                    tr.hdDenied,
                    style: t.caption.copyWith(color: context.colors.accent),
                  ),
                ],
                if (h.access == HealthAccess.unavailable) ...[
                  const SizedBox(height: 12),
                  Text(
                    tr.hdUnavailable,
                    style: t.caption.copyWith(color: context.colors.accent),
                  ),
                ],
                const SizedBox(height: 16),
                AppButton(
                  key: const Key('health-connect'),
                  label: defaultTargetPlatform == TargetPlatform.iOS
                      ? tr.hdConnectApple
                      : tr.hdConnect,
                  icon: CupertinoIcons.heart_fill,
                  onPressed: () => h.connect(s.profile.quitDate),
                ),
              ],
            ),
          );
        }
        if (h.loading && h.trend.isEmpty) {
          return const Padding(
            padding: EdgeInsets.only(top: 40),
            child: Center(child: CupertinoActivityIndicator()),
          );
        }
        final hd = h.trend;
        if (hd.isEmpty) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: Text(tr.hdTooLittle, style: t.callout),
          );
        }
        return AppSection(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          header: tr.hdLast2Weeks,
          footer: tr.hdFooter,
          children: [
            if (hd.hasHeartRate)
              _Metric(
                title: tr.hdRestingHr,
                value: '${hd.restingHrAfter!.round()} ${tr.hdBpm}',
                delta: hd.heartRateDelta,
                unit: tr.hdBpm,
                lowerIsBetter: true,
              ),
            if (hd.hasSteps)
              _Metric(
                title: tr.hdSteps,
                value: '${hd.stepsAfter!.round()}',
                delta: hd.stepsDelta,
                unit: '',
                lowerIsBetter: false,
              ),
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.title,
    required this.value,
    required this.delta,
    required this.unit,
    required this.lowerIsBetter,
  });

  final String title;
  final String value;
  final double? delta;
  final String unit;
  final bool lowerIsBetter;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    final d = delta;
    final good = d == null ? null : (lowerIsBetter ? d < 0 : d > 0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: t.label),
          const SizedBox(height: 8),
          Text(value, style: t.numeral),
          if (d != null && d.abs() >= 1) ...[
            const SizedBox(height: 6),
            Text(
              tr.hdDelta(
                d > 0 ? '+' : '−',
                d.abs().round(),
                unit.isEmpty ? '' : ' $unit',
              ),
              style: t.callout.copyWith(
                color: good == true ? c.ink : c.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
