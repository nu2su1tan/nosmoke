import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../app/links.dart';
import '../../../core/services/contact_picker.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/utils/number_parsing.dart';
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
    required this.onProfileChanged,
    required this.account,
    required this.plan,
    this.analytics = const NoAnalytics(),
    this.contacts = const NativeContactPicker(),
    this.personal,
  });

  final Profile profile;
  final SettingsController settings;
  final Future<void> Function() onReset;
  final Future<void> Function(Profile profile) onProfileChanged;
  final AccountController account;
  final PlanController plan;
  final AnalyticsService analytics;
  final ContactPicker contacts;

  /// Блок «Под себя» (SOS, оформление, отчёт); строится снаружи из сессии.
  final Widget? personal;

  Future<void> _pickLimit(BuildContext context, int current) async {
    final v = await _pickNumber(
      context,
      current: current,
      min: 1,
      max: 60,
      altLabel: tr.setByPlan,
      onAlt: () => settings.setDailyLimit(null),
    );
    if (v != null) await settings.setDailyLimit(v);
  }

  Future<void> _update(Profile updated) => onProfileChanged(updated);

  Future<void> _pickStartDate(BuildContext context) async {
    var value = dateOnly(profile.quitDate);
    final now = DateTime.now();
    // Дата старта может быть раньше трёх лет назад (давний профиль) или
    // позже 90 дней: колесо падает, если начальная дата вне границ.
    var min = DateTime(now.year - 3);
    var max = DateTime(now.year, now.month, now.day + 90);
    if (value.isBefore(min)) min = value;
    if (value.isAfter(max)) max = value;
    final ok = await _bottomPicker(
      context,
      CupertinoDatePicker(
        mode: CupertinoDatePickerMode.date,
        initialDateTime: value,
        minimumDate: min,
        maximumDate: max,
        onDateTimeChanged: (d) => value = d,
      ),
    );
    if (ok == true && dateOnly(value) != dateOnly(profile.quitDate)) {
      await _update(profile.copyWith(quitDate: dateOnly(value)));
    }
  }

  Future<void> _pickMode(BuildContext context) async {
    final mode = await showCupertinoModalPopup<QuitMode>(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(tr.setMode),
        actions: [
          for (final (m, title, sub) in [
            (QuitMode.cold, tr.onbModeCold, tr.onbModeColdSub),
            (QuitMode.gradual, tr.onbModeGradual, tr.onbModeGradualSub),
          ])
            CupertinoActionSheetAction(
              isDefaultAction: m == profile.quitMode,
              onPressed: () => Navigator.pop(ctx, m),
              child: Column(
                children: [
                  Text(title),
                  Text(sub, style: const TextStyle(fontSize: 13)),
                ],
              ),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(ctx),
          child: Text(tr.cancel),
        ),
      ),
    );
    if (mode != null && mode != profile.quitMode) {
      await _update(profile.copyWith(quitMode: mode));
    }
  }

  Future<void> _pickPrice(BuildContext context) async {
    final price = await showAppSheet<double>(
      context,
      builder: (_) => _PriceSheet(profile: profile),
    );
    if (price != null && price != profile.packPrice) {
      await _update(profile.copyWith(packPrice: price));
    }
  }

  /// Выбор целого числа колесом снизу. [onAlt] — левая кнопка (например,
  /// «По плану»); иначе слева «Отмена».
  Future<int?> _pickNumber(
    BuildContext context, {
    required int current,
    required int min,
    required int max,
    String? altLabel,
    VoidCallback? onAlt,
  }) async {
    var value = current.clamp(min, max);
    final ok = await _bottomPicker(
      context,
      CupertinoPicker(
        itemExtent: 40,
        scrollController: FixedExtentScrollController(initialItem: value - min),
        onSelectedItemChanged: (i) => value = i + min,
        children: [for (var i = min; i <= max; i++) Center(child: Text('$i'))],
      ),
      altLabel: altLabel,
      onAlt: onAlt,
    );
    return ok == true ? value : null;
  }

  /// Нижняя панель с колесом: true — нажато «Готово».
  Future<bool?> _bottomPicker(
    BuildContext context,
    Widget picker, {
    String? altLabel,
    VoidCallback? onAlt,
  }) {
    final c = context.colors;
    return showCupertinoModalPopup<bool>(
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
                      onAlt?.call();
                      Navigator.pop(ctx, false);
                    },
                    child: Text(altLabel ?? tr.cancel),
                  ),
                  CupertinoButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(tr.done),
                  ),
                ],
              ),
              Expanded(child: picker),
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
                    _FriendRow(settings: settings, contacts: contacts),
                  ],
                ),
              ),
              ?personal,
              AppSection(
                header: tr.setPlan,
                footer: tr.setPlanFooter,
                children: [
                  AppRow(
                    title: tr.setStartDate,
                    trailing: _Value(
                      formatDate(profile.quitDate),
                      chevron: true,
                    ),
                    onTap: () => _pickStartDate(context),
                  ),
                  AppRow(
                    title: tr.setMode,
                    trailing: _Value(
                      profile.quitMode == QuitMode.cold
                          ? tr.onbModeCold
                          : tr.onbModeGradual,
                      chevron: true,
                    ),
                    onTap: () => _pickMode(context),
                  ),
                  AppRow(
                    title: tr.setCigsPerDay,
                    trailing: _Value('${profile.cigsPerDay}', chevron: true),
                    onTap: () async {
                      final v = await _pickNumber(
                        context,
                        current: profile.cigsPerDay,
                        min: 1,
                        max: 80,
                      );
                      if (v != null && v != profile.cigsPerDay) {
                        await _update(profile.copyWith(cigsPerDay: v));
                      }
                    },
                  ),
                  AppRow(
                    title: tr.setPackPrice,
                    trailing: _Value(
                      profile.money(profile.packPrice),
                      chevron: true,
                    ),
                    onTap: () => _pickPrice(context),
                  ),
                  AppRow(
                    title: tr.setCigsPerPack,
                    trailing: _Value('${profile.cigsPerPack}', chevron: true),
                    onTap: () async {
                      final v = await _pickNumber(
                        context,
                        current: profile.cigsPerPack,
                        min: 5,
                        max: 50,
                      );
                      if (v != null && v != profile.cigsPerPack) {
                        await _update(profile.copyWith(cigsPerPack: v));
                      }
                    },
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
                        await _update(profile.copyWith(currency: cur));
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

/// Новая цена пачки.
class _PriceSheet extends StatefulWidget {
  const _PriceSheet({required this.profile});

  final Profile profile;

  @override
  State<_PriceSheet> createState() => _PriceSheetState();
}

class _PriceSheetState extends State<_PriceSheet> {
  late final _ctrl = TextEditingController(
    text: widget.profile.packPrice == widget.profile.packPrice.roundToDouble()
        ? widget.profile.packPrice.round().toString()
        : widget.profile.packPrice.toString(),
  );

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double? get _value => parsePackPrice(_ctrl.text);

  @override
  Widget build(BuildContext context) {
    final cur = widget.profile.currency;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitle(tr.setPackPrice),
          AppTextField(
            controller: _ctrl,
            fieldKey: const Key('price-field'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            suffix: cur.isEmpty
                ? null
                : Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: Text(cur, style: context.type.body),
                  ),
          ),
          const SizedBox(height: 20),
          AppButton(
            label: tr.save,
            onPressed: _value == null
                ? null
                : () => Navigator.pop(context, _value),
          ),
        ],
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.settings, required this.contacts});

  final SettingsController settings;
  final ContactPicker contacts;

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
        final friend = await showFriendDialog(
          context,
          initial: f,
          contacts: contacts,
        );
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
