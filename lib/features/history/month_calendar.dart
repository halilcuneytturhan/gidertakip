import 'package:flutter/material.dart';

import '../../app/theme/app_palette.dart';
import '../../app/theme/app_dimens.dart';
import '../../app/theme/app_text.dart';
import '../../core/utils/day.dart';
import '../../core/utils/money.dart';
import '../../core/widgets/common.dart';

/// Pazartesi ile başlayan ay takvimi; her günün altında o gün harcanan
/// tutar (TL) yazar.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.today,
    required this.selectedDay,
    required this.totals,
    required this.onPrevious,
    required this.onNext,
    required this.onSelect,
    this.lastDay,
  });

  /// Ayın 1'i.
  final DateTime month;
  final DateTime today;
  final int selectedDay;

  /// Gün → kuruş.
  final Map<int, int> totals;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final ValueChanged<int> onSelect;

  /// Verilirse bu günden sonraki günler seçilemez ve sonraki aya geçilmez
  /// (geçmiş güne ekleme ekranı).
  final DateTime? lastDay;

  bool get _canGoNext {
    final last = lastDay;
    if (last == null) return true;
    return DateTime(
      month.year,
      month.month + 1,
    ).isBefore(DateTime(last.year, last.month, last.day + 1));
  }

  @override
  Widget build(BuildContext context) {
    final days = Day.daysInMonth(month.year, month.month);
    final lead = month.weekday - 1; // Pazartesi = 0
    final slots = ((lead + days) / 7).ceil() * 7;

    return AppCard(
      radius: AppDimens.heroRadius,
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 12),
      child: Column(
        children: [
          SizedBox(
            height: 52,
            child: Row(
              children: [
                _RoundButton(
                  icon: Icons.chevron_left_rounded,
                  tooltip: 'Önceki ay',
                  onPressed: onPrevious,
                ),
                Expanded(
                  child: Text(
                    Day.monthYear(month),
                    textAlign: TextAlign.center,
                    style: context.text.heading,
                  ),
                ),
                _RoundButton(
                  icon: Icons.chevron_right_rounded,
                  tooltip: 'Sonraki ay',
                  onPressed: _canGoNext ? onNext : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final name in Day.weekdaysShort)
                Expanded(
                  child: Text(
                    name,
                    textAlign: TextAlign.center,
                    style: context.text.label,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          for (var row = 0; row < slots ~/ 7; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _cell(context, row * 7 + col - lead + 1, days),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, int day, int days) {
    if (day < 1 || day > days) return const SizedBox(height: 54);
    final date = DateTime(month.year, month.month, day);
    final total = totals[day] ?? 0;
    final selected = day == selectedDay;
    final isToday = Day.same(date, today);
    final enabled = lastDay == null || !date.isAfter(lastDay!);
    final numberColor = selected
        ? context.palette.onGreen
        : enabled
        ? context.palette.textPrimary
        : context.palette.border;
    final amountColor = selected
        ? context.palette.greenSoft
        : context.palette.textSecondary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: Semantics(
        button: true,
        enabled: enabled,
        selected: selected,
        label:
            '$day ${Day.months[month.month - 1]}, '
            '${total > 0 ? Money.format(total) : 'harcama yok'}',
        excludeSemantics: true,
        child: Material(
          color: selected ? context.palette.green : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusDay),
            side: isToday && !selected
                ? BorderSide(color: context.palette.green, width: 1.4)
                : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? () => onSelect(day) : null,
            child: SizedBox(
              height: 54,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$day',
                    style: context.text.subheading.copyWith(
                      color: numberColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  SizedBox(
                    height: 15,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        total > 0 ? Money.compact(total) : '',
                        style: context.text.label.copyWith(
                          color: amountColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: context.palette.background,
        foregroundColor: context.palette.textPrimary,
        disabledBackgroundColor: context.palette.background,
        disabledForegroundColor: context.palette.border,
        minimumSize: const Size(44, 44),
      ),
      icon: Icon(icon, size: 24),
    );
  }
}
