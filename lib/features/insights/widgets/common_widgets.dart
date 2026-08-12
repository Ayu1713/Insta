import 'package:flutter/material.dart';

import '../../../core/theme/instagram_theme.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.infoText,
    this.padding = const EdgeInsets.fromLTRB(16, 22, 16, 14),
  });

  final String title;
  final String? infoText;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: IgColors.textPrimary,
                letterSpacing: -0.3,
                height: 1.2,
              ),
            ),
          ),
          if (infoText != null) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                  ),
                  builder: (_) => Padding(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                    child: Text(
                      infoText!,
                      style: const TextStyle(fontSize: 15, height: 1.4),
                    ),
                  ),
                );
              },
              child: const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Icon(
                  Icons.info_outline,
                  size: 20,
                  color: IgColors.textPrimary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

enum FilterPillStyle {
  /// Views over time: selected = dark fill + white text (WA0010)
  filled,

  /// Audience Age/Country/Gender: selected = light grey fill (WA0014)
  soft,
}

class FilterPills extends StatelessWidget {
  const FilterPills({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.style = FilterPillStyle.soft,
  });

  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final FilterPillStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: options.map((o) {
          final active = o == selected;
          final Color bg;
          final Color border;
          final Color text;
          if (style == FilterPillStyle.filled) {
            bg = active ? IgColors.pillSelected : Colors.transparent;
            border = active ? IgColors.pillSelected : IgColors.divider;
            text = active ? Colors.white : IgColors.textPrimary;
          } else {
            bg = active ? IgColors.pillBg : Colors.transparent;
            border = active ? Colors.transparent : IgColors.divider;
            text = IgColors.textPrimary;
          }
          return Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => onSelected(o),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: border, width: 1),
                ),
                child: Text(
                  o,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w400,
                    color: text,
                    height: 1.1,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class LabeledPercentBar extends StatelessWidget {
  const LabeledPercentBar({
    super.key,
    required this.label,
    required this.percent,
    this.color = IgColors.magenta,
    this.maxPercent = 100,
  });

  final String label;
  final double percent;
  final Color color;
  final double maxPercent;

  @override
  Widget build(BuildContext context) {
    final fraction = (percent / maxPercent).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: IgColors.textPrimary,
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  alignment: Alignment.centerLeft,
                  children: [
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        color: IgColors.cardBg,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      curve: Curves.easeOut,
                      height: 10,
                      width: constraints.maxWidth * fraction,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 56,
            child: Text(
              '${percent.toStringAsFixed(1)}%',
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: IgColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Label + percent on top, full-width bar below (sources + followers).
class StackedPercentBar extends StatelessWidget {
  const StackedPercentBar({
    super.key,
    required this.label,
    required this.percent,
    this.color = IgColors.magenta,
  });

  final String label;
  final double percent;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final fraction = (percent / 100).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                    color: IgColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '${percent.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: IgColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: IgColors.cardBg,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeOut,
                    height: 8,
                    width: constraints.maxWidth * fraction,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class MetricListRow extends StatelessWidget {
  const MetricListRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w400,
                color: IgColors.textPrimary,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: IgColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
