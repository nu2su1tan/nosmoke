import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/links.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/haptics.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../profile/domain/profile.dart';
import '../../account/presentation/account_controller.dart';
import '../../../app/features.dart';
import '../../account/presentation/server_dialog.dart';
import '../../plan/presentation/paywall_screen.dart';
import '../../plan/presentation/plan_controller.dart';
import '../../profile/domain/currencies.dart';
import '../../profile/presentation/currency_picker.dart';
import 'friend_dialog.dart';
import 'settings_controller.dart';
import '../../../l10n/tr.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.profile,
    required this.settings,
    required this.onReset,
    required this.onCurrencyChanged,
    required this.account,
    required this.plan,
    this.analytics = const NoAnalytics(),
  });

  final Profile profile;
  final SettingsController settings;
  final Future<void> Function() onReset;
  final Future<void> Function(String currency) onCurrencyChanged;
  final AccountController account;
  final PlanController plan;
  final AnalyticsService analytics;

  Future<void> _pickLimit(BuildContext context, int current) async {
    var value = current.clamp(1, 60);
    final c = context.colors;
    await showCupertinoModalPopup<void>(
      context: context,
      builder: (ctx) => Container(
        height: 330,
        color: c.bg,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    onPressed: () {
                      settings.setDailyLimit(null);
                      Navigator.pop(ctx);
                    },
                    child: Text(tr.setByPlan),
                  ),
                  CupertinoButton(
                    onPressed: () {
                      settings.setDailyLimit(value);
                      Navigator.pop(ctx);
                    },
                    child: Text(tr.done),
                  ),
                ],
              ),
              Expanded(
                child: CupertinoPicker(
                  itemExtent: 40,
                  scrollController: FixedExtentScrollController(
                    initialItem: value - 1,
                  ),
                  onSelectedItemChanged: (i) => value = i + 1,
                  children: [
                    for (var i = 1; i <= 60; i++) Center(child: Text('$i')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LargeTitlePage(
      title: tr.setTitle,
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            children: [
              ListenableBuilder(
                listenable: settings,
                builder: (context, _) => AppSection(
                  header: tr.support,
                  children: [
                    AppRow(
                      title: tr.setReminders,
                      subtitle: tr.setRemindersSub,
                      trailing: CupertinoSwitch(
                        value: settings.notificationsEnabled,
                        activeTrackColor: c.positive,
                        onChanged: (v) async {
                          Haptics.selection();
                          final messenger = ScaffoldMessenger.of(context);
                          final ok = await settings.setNotificationsEnabled(v);
                          if (!ok) {
                            messenger.showSnackBar(
                              SnackBar(content: Text(tr.setNoPermission)),
                            );
                          }
                        },
                      ),
                    ),
                    _FriendRow(settings: settings),
                  ],
                ),
              ),
              AppSection(
                header: tr.setPlan,
                children: [
                  AppRow(
                    title: tr.setStartDate,
                    trailing: _Value(formatDate(profile.quitDate)),
                  ),
                  AppRow(
                    title: tr.setMode,
                    trailing: _Value(
                      profile.quitMode == QuitMode.cold
                          ? tr.onbModeCold
                          : tr.onbModeGradual,
                    ),
                  ),
                  if (profile.quitMode == QuitMode.gradual)
                    ListenableBuilder(
                      listenable: settings,
                      builder: (context, _) {
                        final custom = settings.dailyLimit;
                        final shown =
                            custom ?? profile.dailyLimit(DateTime.now());
                        return AppRow(
                          title: tr.setLimit,
                          subtitle: custom == null
                              ? tr.setLimitPlan
                              : tr.setLimitCustom,
                          trailing: _Value('$shown', chevron: true),
                          onTap: () => _pickLimit(context, shown),
                        );
                      },
                    ),
                  AppRow(
                    title: tr.setCurrency,
                    trailing: _Value(
                      profile.currency.isEmpty
                          ? tr.setCurrencyNone
                          : _currencyLabel(profile.currency),
                      chevron: true,
                    ),
                    onTap: () async {
                      final cur = await showCurrencyPicker(
                        context,
                        current: profile.currency,
                      );
                      if (cur != null && cur != profile.currency) {
                        await onCurrencyChanged(cur);
                      }
                    },
                  ),
                ],
              ),
              if (communityEnabled)
                ListenableBuilder(
                  listenable: Listenable.merge([account, settings]),
                  builder: (context, _) => AppSection(
                    header: tr.setCommunity,
                    footer: tr.setServerFooter,
                    children: [
                      AppRow(
                        title: tr.setServer,
                        subtitle: account.connected
                            ? tr.setConnectedAs(account.account!.nick)
                            : tr.setNotConnected,
                        trailing: const _Value('', chevron: true),
                        onTap: () => showServerDialog(context, account),
                      ),
                      if (account.connected)
                        AppRow(
                          title: tr.setDisconnect,
                          subtitle: tr.setDisconnectSub,
                          destructive: true,
                          onTap: () async {
                            final ok = await confirmDestructive(
                              context,
                              title: tr.setDisconnectQ,
                              message: tr.setDisconnectMsg,
                              confirmLabel: tr.delete,
                            );
                            if (ok) await account.deleteRemote();
                          },
                        ),
                    ],
                  ),
                ),
              if (plan.paywall)
                ListenableBuilder(
                  listenable: plan,
                  builder: (context, _) => AppSection(
                    header: tr.setSubscription,
                    children: [
                      AppRow(
                        title: 'NoSmoke+',
                        subtitle: plan.isPremium
                            ? tr.setSubActive
                            : tr.setSubFeatures,
                        trailing: const _Value('', chevron: true),
                        onTap: () => Navigator.of(context).push<void>(
                          CupertinoPageRoute(
                            fullscreenDialog: true,
                            builder: (_) => PaywallScreen(plan: plan),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (analytics.available || privacyPolicyUrl.isNotEmpty)
                StatefulBuilder(
                  builder: (context, setState) => AppSection(
                    header: tr.setPrivacy,
                    children: [
                      if (privacyPolicyUrl.isNotEmpty)
                        AppRow(
                          title: tr.setPrivacyPolicy,
                          trailing: const _Value('', chevron: true),
                          onTap: () => openExternalUrl(privacyPolicyUrl),
                        ),
                      if (analytics.available)
                        AppRow(
                          title: tr.setAnalytics,
                          subtitle: tr.setAnalyticsSub,
                          trailing: CupertinoSwitch(
                            key: const Key('analytics-switch'),
                            value: analytics.enabled,
                            activeTrackColor: c.positive,
                            onChanged: (v) async {
                              Haptics.selection();
                              await analytics.setEnabled(v);
                              setState(() {});
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              AppSection(
                header: tr.setData,
                children: [
                  AppRow(
                    title: tr.setReset,
                    subtitle: tr.setResetSub,
                    destructive: true,
                    onTap: () async {
                      final ok = await confirmDestructive(
                        context,
                        title: tr.setResetQ,
                        message: tr.setResetMsg,
                        confirmLabel: tr.delete,
                      );
                      if (ok) await onReset();
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.settings});

  final SettingsController settings;

  @override
  Widget build(BuildContext context) {
    final f = settings.friend;
    return AppRow(
      title: tr.setFriend,
      subtitle: f == null ? tr.setFriendNone : '${f.displayName} · ${f.phone}',
      trailing: f == null
          ? const _Value('', chevron: true)
          : CupertinoButton(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              onPressed: () => settings.setFriend(null),
              child: Tooltip(
                message: tr.setRemoveContact,
                child: Icon(
                  CupertinoIcons.trash,
                  size: 20,
                  color: context.colors.accent,
                ),
              ),
            ),
      onTap: () async {
        final friend = await showFriendDialog(context, initial: f);
        if (friend != null) await settings.setFriend(friend);
      },
    );
  }
}

class _Value extends StatelessWidget {
  const _Value(this.text, {this.chevron = false});

  final String text;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text.isNotEmpty)
          Flexible(
            child: Text(
              text,
              style: context.type.body.copyWith(color: c.inkSecondary),
            ),
          ),
        if (chevron) ...[
          const SizedBox(width: 6),
          Icon(CupertinoIcons.chevron_right, size: 14, color: c.inkTertiary),
        ],
      ],
    );
  }
}

/// «₸ KZT» для валюты из справочника, иначе как ввёл пользователь.
String _currencyLabel(String symbol) {
  final c = currencyBySymbol(symbol);
  return c == null || c.symbol == c.code ? symbol : '${c.symbol} ${c.code}';
}
