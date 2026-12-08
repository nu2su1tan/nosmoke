import 'package:flutter/cupertino.dart';

import '../../../core/ui/app_button.dart';
import '../../../core/ui/app_chip.dart';
import '../../../core/ui/app_colors.dart';
import '../../../core/ui/app_overlays.dart';
import '../../../core/ui/app_section.dart';
import '../../../core/ui/app_text_field.dart';
import '../../../core/ui/app_type.dart';
import '../../../core/ui/large_title_page.dart';
import '../../../core/utils/formatters.dart';
import '../../profile/domain/profile.dart';
import '../domain/craving_entry.dart';
import 'diary_controller.dart';
import '../../../l10n/tr.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({
    super.key,
    required this.diary,
    this.onOpenAnalytics,
    this.onOpenPlans,
  });

  final DiaryController diary;

  /// Открыть планы «если — то» (NoSmoke+). Null — строки нет.
  final VoidCallback? onOpenPlans;

  /// Открыть подробную аналитику (NoSmoke+). Null — строки нет.
  final VoidCallback? onOpenAnalytics;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return LargeTitlePage(
      title: tr.diaryTitle,
      slivers: [
        SliverToBoxAdapter(
          child: ListenableBuilder(
            listenable: diary,
            builder: (context, _) {
              final entries = diary.entries;
              final addButton = Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: AppButton(
                  key: const Key('diary-add'),
                  label: tr.diaryAdd,
                  icon: CupertinoIcons.plus,
                  style: AppButtonStyle.outlined,
                  onPressed: () => _add(context),
                ),
              );
              if (entries.isEmpty) {
                return Column(children: [const _Empty(), addButton]);
              }
              // Записи по дням: «Сегодня», «Вчера», дальше даты.
              final now = DateTime.now();
              final days = <DateTime, List<CravingEntry>>{};
              for (final e in entries) {
                (days[dateOnly(e.at)] ??= []).add(e);
              }
              return Column(
                children: [
                  addButton,
                  _Insights(
                    diary: diary,
                    onOpenAnalytics: onOpenAnalytics,
                    onOpenPlans: onOpenPlans,
                  ),
                  for (final day in days.entries)
                    AppSection(
                      header: formatDayHeader(day.key, now),
                      children: [
                        for (final e in day.value)
                          Dismissible(
                            key: ValueKey(e.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: c.accent,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 16),
                              child: Icon(
                                CupertinoIcons.trash,
                                color: c.onAccent,
                              ),
                            ),
                            onDismissed: (_) => diary.remove(e.id),
                            child: ColoredBox(
                              color: c.bg,
                              child: AppRow(
                                // Без красного: запись в дневнике — не провал.
                                leading: StatusDot(
                                  color: e.overcame
                                      ? c.positive
                                      : c.inkTertiary,
                                ),
                                title: e.trigger?.label ?? tr.diaryNoTrigger,
                                subtitle:
                                    '${two(e.at.hour)}:${two(e.at.minute)}'
                                    '${tr.diaryStrength(e.intensity)}'
                                    '${e.helped.isEmpty ? '' : tr.diaryHelped(copingLabel(e.helped).toLowerCase())}'
                                    '${e.note.isEmpty ? '' : '\n${e.note}'}',
                              ),
                            ),
                          ),
                      ],
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _add(BuildContext context) async {
    final entry = await showAppSheet<CravingEntry>(
      context,
      builder: (_) => const _EntrySheet(),
    );
    if (entry != null) await diary.add(entry);
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr.diaryEmptyTitle, style: t.headline),
          const SizedBox(height: 8),
          Text(tr.diaryEmptyBody, style: t.callout),
        ],
      ),
    );
  }
}

class _Insights extends StatelessWidget {
  const _Insights({
    required this.diary,
    this.onOpenAnalytics,
    this.onOpenPlans,
  });

  final VoidCallback? onOpenPlans;

  final DiaryController diary;
  final VoidCallback? onOpenAnalytics;

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final i = diary.insights;
    final String text;
    if (i.topTrigger == null && i.peakHour == null) {
      text = tr.diaryNeedMore;
    } else {
      final parts = <String>[
        if (i.topTrigger != null)
          tr.diaryMostOften(i.topTrigger!.label.toLowerCase()),
        if (i.peakHour != null) tr.diaryPeak(two(i.peakHour!)),
      ];
      text = parts.join('\n');
    }
    return AppSection(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      header: tr.diaryPatterns,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Text(text, style: t.headline.copyWith(fontSize: 19)),
        ),
        if (onOpenAnalytics != null)
          AppRow(
            key: const Key('diary-analytics'),
            title: tr.caRow,
            subtitle: tr.caRowSub,
            leading: const Icon(CupertinoIcons.chart_bar_square, size: 22),
            trailing: Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: context.colors.inkTertiary,
            ),
            onTap: onOpenAnalytics,
          ),
        if (onOpenPlans != null)
          AppRow(
            key: const Key('diary-plans'),
            title: tr.plTitle,
            subtitle: tr.plRowSub,
            leading: const Icon(CupertinoIcons.arrow_branch, size: 22),
            trailing: Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: context.colors.inkTertiary,
            ),
            onTap: onOpenPlans,
          ),
      ],
    );
  }
}

class _EntrySheet extends StatefulWidget {
  const _EntrySheet();

  @override
  State<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<_EntrySheet> {
  Trigger? _trigger;
  double _intensity = 3;
  bool _overcame = true;
  String _helped = '';
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.type;
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SheetTitle(tr.diaryNewEntry),
          const SizedBox(height: 8),
          Text(tr.sosWhatTriggered, style: t.label),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final tr in Trigger.values)
                AppChip(
                  label: tr.label,
                  selected: _trigger == tr,
                  onTap: () =>
                      setState(() => _trigger = _trigger == tr ? null : tr),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Text(tr.diaryIntensity, style: t.label),
              const Spacer(),
              Text('${_intensity.round()}/5', style: t.bodyStrong),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: CupertinoSlider(
              value: _intensity,
              min: 1,
              max: 5,
              divisions: 4,
              activeColor: c.ink,
              onChanged: (v) => setState(() => _intensity = v),
            ),
          ),
          Row(
            children: [
              Expanded(child: Text(tr.sosOvercame, style: t.body)),
              CupertinoSwitch(
                value: _overcame,
                activeTrackColor: c.positive,
                onChanged: (v) => setState(() => _overcame = v),
              ),
            ],
          ),
          if (_overcame) ...[
            const SizedBox(height: 16),
            Text(tr.sosWhatHelped, style: t.label),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in copingActions)
                  AppChip(
                    label: copingLabel(a),
                    selected: _helped == a,
                    onTap: () =>
                        setState(() => _helped = _helped == a ? '' : a),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          AppTextField(
            controller: _note,
            label: tr.diaryNote,
            placeholder: tr.onbOptional,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: tr.save,
            onPressed: () => Navigator.pop(
              context,
              CravingEntry(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                at: DateTime.now(),
                trigger: _trigger,
                intensity: _intensity.round(),
                overcame: _overcame,
                helped: _overcame ? _helped : '',
                note: _note.text.trim(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
