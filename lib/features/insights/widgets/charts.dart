import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/theme/instagram_theme.dart';
import '../../../data/models/insight_data.dart';

class ViewsOverTimeChart extends StatelessWidget {
  const ViewsOverTimeChart({super.key, required this.series});

  final ViewsSeries series;

  @override
  Widget build(BuildContext context) {
    // Fixed 0→2h domain so labels land exactly at 0 / 1h / 2h like Instagram.
    // Shorter "This reel" series maps onto the early portion of that domain.
    const maxX = 2.0;
    final typical = series.typicalReel;
    final thisReel = series.thisReel;
    final typicalLast = (typical.length - 1).clamp(1, 100000);
    final thisLast = (thisReel.length - 1).clamp(0, 100000);

    final typicalSpots = <FlSpot>[
      for (var i = 0; i < typical.length; i++)
        FlSpot(
          typical.length <= 1 ? 0 : (i / typicalLast) * maxX,
          typical[i],
        ),
    ];
    final thisEndX = thisReel.length <= 1
        ? 0.0
        : maxX * (thisLast / typicalLast).clamp(0.0, 1.0);
    final thisSpots = <FlSpot>[
      for (var i = 0; i < thisReel.length; i++)
        FlSpot(
          thisReel.length <= 1 ? 0 : (i / thisLast) * thisEndX,
          thisReel[i],
        ),
    ];

    final maxY = [
      ...thisReel,
      ...typical,
      1.0,
    ].reduce((a, b) => a > b ? a : b);
    final paddedMax = _niceMax(maxY);
    final labels = series.dateLabels;
    final midLabel = labels.length >= 3 ? labels[labels.length ~/ 2] : '';
    final startLabel = labels.isNotEmpty ? labels.first : '0';
    final endLabel = labels.length >= 2 ? labels.last : '';

    const axisStyle = TextStyle(
      fontSize: 12,
      color: IgColors.textSecondary,
      height: 1,
    );
    final midY = paddedMax / 2;

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 4, 14, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Manual Y labels — never clipped by fl_chart.
                SizedBox(
                  width: 28,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(IgFormat.chartAxis(paddedMax), style: axisStyle),
                      Text(IgFormat.chartAxis(midY), style: axisStyle),
                      const Text('0', style: axisStyle),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: maxX,
                      minY: 0,
                      maxY: paddedMax,
                      clipData: const FlClipData.none(),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: midY,
                        checkToShowHorizontalLine: (v) {
                          return (v - 0).abs() < 0.01 ||
                              (v - midY).abs() < paddedMax * 0.02 ||
                              (v - paddedMax).abs() < paddedMax * 0.02;
                        },
                        getDrawingHorizontalLine: (v) => const FlLine(
                          color: Color(0xFFE6E6E6),
                          strokeWidth: 1,
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      titlesData: const FlTitlesData(
                        show: false,
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: typicalSpots,
                          isCurved: true,
                          curveSmoothness: 0.1,
                          preventCurveOverShooting: true,
                          color: IgColors.chartGray,
                          barWidth: 2.2,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                          dashArray: const [4, 4],
                        ),
                        LineChartBarData(
                          spots: thisSpots,
                          isCurved: true,
                          curveSmoothness: 0.05,
                          preventCurveOverShooting: true,
                          color: IgColors.magenta,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      lineTouchData: const LineTouchData(enabled: false),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          // Manual X labels — evenly spaced under the plot only.
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(startLabel, style: axisStyle),
                if (midLabel.isNotEmpty) Text(midLabel, style: axisStyle),
                if (endLabel.isNotEmpty) Text(endLabel, style: axisStyle),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(left: 36),
            child: Row(
              children: [
                _DotLegend(color: IgColors.magenta, label: 'This reel'),
                SizedBox(width: 16),
                _DotLegend(
                  color: IgColors.chartGray,
                  label: 'Your typical reel',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _niceMax(double maxY) {
    if (maxY <= 0) return 1;
    if (maxY <= 100) return 100;
    if (maxY <= 1000) {
      return ((maxY / 100).ceil() * 100).toDouble();
    }
    return ((maxY / 1000).ceil() * 1000).toDouble();
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: IgColors.textSecondary),
        ),
      ],
    );
  }
}

class RetentionChart extends StatelessWidget {
  const RetentionChart({
    super.key,
    required this.curve,
    required this.durationSeconds,
    this.maxY = 100,
  });

  final List<double> curve;
  final int durationSeconds;
  final double maxY;

  @override
  Widget build(BuildContext context) {
    final spots = <FlSpot>[
      for (var i = 0; i < curve.length; i++) FlSpot(i.toDouble(), curve[i]),
    ];
    return SizedBox(
      height: 180,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (curve.length - 1).toDouble().clamp(1, 1000),
            minY: 0,
            maxY: maxY,
            clipData: const FlClipData.all(),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: maxY / 2,
              getDrawingHorizontalLine: (v) =>
                  const FlLine(color: Color(0xFFEFEFEF), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: maxY / 2,
                  getTitlesWidget: (value, meta) {
                    final show =
                        (value - 0).abs() < 0.01 ||
                        (value - maxY / 2).abs() < maxY * 0.02 ||
                        (value - maxY).abs() < maxY * 0.02;
                    if (!show) return const SizedBox.shrink();
                    return Text(
                      '${value.round()}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: IgColors.textSecondary,
                      ),
                    );
                  },
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 24,
                  getTitlesWidget: (value, meta) {
                    final last = (curve.length - 1).toDouble();
                    if (value == 0) {
                      return const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Text(
                          '0:00',
                          style: TextStyle(
                            fontSize: 11,
                            color: IgColors.textSecondary,
                          ),
                        ),
                      );
                    }
                    if ((value - last).abs() < 0.01) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          IgFormat.durationLabel(durationSeconds),
                          style: const TextStyle(
                            fontSize: 11,
                            color: IgColors.textSecondary,
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: spots,
                isCurved: true,
                curveSmoothness: 0.28,
                preventCurveOverShooting: true,
                color: IgColors.magenta,
                barWidth: 2.5,
                isStrokeCapRound: true,
                dotData: const FlDotData(show: false),
              ),
            ],
            lineTouchData: const LineTouchData(enabled: false),
          ),
        ),
      ),
    );
  }
}
