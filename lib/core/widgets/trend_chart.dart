import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

class ChartPoint {
  const ChartPoint({required this.time, required this.value});
  final DateTime time;
  final int value;
}

class TrendChart extends StatefulWidget {
  const TrendChart({
    super.key,
    required this.points,
    this.height = 130,
    this.emptyLabel,
  });
  final List<ChartPoint> points;
  final double height;
  final String? emptyLabel;
  @override
  State<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends State<TrendChart> {
  DateTime? selection;
  @override
  Widget build(BuildContext context) {
    final sorted = widget.points.toList()
      ..sort((a, b) => a.time.compareTo(b.time));
    if (sorted.isEmpty) return Text(widget.emptyLabel ?? '');
    final data = sorted.length <= 24
        ? sorted
        : List.generate(
            24,
            (i) => sorted[(i * (sorted.length - 1) / 23).round()],
          );
    final last = data.length - 1;
    final found = data.indexWhere((v) => v.time == selection);
    final index = found < 0 ? last : found;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final colors = Theme.of(context).colorScheme;
    final fmt = DateFormat('dd.MM HH:mm');
    String time(int i) => fmt.format(data[i].time.toLocal());
    final label = '${time(index)} · ${data[index].value}';
    void choose(int i) =>
        setState(() => selection = data[i.clamp(0, last)].time);
    void step(int n) => choose(index + n);
    return Semantics(
      value: label,
      increasedValue: index < last
          ? '${time(index + 1)} · ${data[index + 1].value}'
          : null,
      decreasedValue: index > 0
          ? '${time(index - 1)} · ${data[index - 1].value}'
          : null,
      onIncrease: index < last ? () => step(1) : null,
      onDecrease: index > 0 ? () => step(-1) : null,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
              step(rtl ? -1 : 1),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
              step(rtl ? 1 : -1),
        },
        child: Focus(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: colors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              LayoutBuilder(
                builder: (context, box) {
                  void pick(Offset offset) {
                    final x =
                        (offset.dx - 8) /
                        (box.maxWidth - 16).clamp(1, double.infinity);
                    choose(((rtl ? 1 - x : x) * last).round());
                  }

                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (e) => pick(e.localPosition),
                    onHorizontalDragUpdate: (e) => pick(e.localPosition),
                    child: SizedBox(
                      height: widget.height,
                      width: box.maxWidth,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        child: IgnorePointer(
                          child: _pulseLine(data, index, colors, rtl),
                        ),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [Text(time(0)), if (last > 0) Text(time(last))],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _pulseLine(
  List<ChartPoint> points,
  int index,
  ColorScheme colors,
  bool rtl,
) {
  final values = points.map((v) => v.value).toList()..sort();
  final padding = values.first == values.last ? 3.0 : 1.0;
  final low = values.first - padding, high = values.last + padding;
  final shown = rtl ? points.reversed.toList() : points;
  final selected = rtl ? points.length - 1 - index : index;
  return LineChart(
    LineChartData(
      minX: 0,
      maxX: points.length == 1 ? 1 : (points.length - 1).toDouble(),
      minY: low,
      maxY: high,
      titlesData: const FlTitlesData(show: false),
      borderData: FlBorderData(show: false),
      lineTouchData: const LineTouchData(enabled: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: (high - low) / 4,
        getDrawingHorizontalLine: (_) =>
            FlLine(color: colors.outlineVariant, strokeWidth: 1),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (final (i, p) in shown.indexed)
              FlSpot(
                shown.length == 1 ? 0.5 : i.toDouble(),
                p.value.toDouble(),
              ),
          ],
          color: colors.onSurface,
          barWidth: 2.5,
          dotData: FlDotData(
            checkToShowDot: (spot, bar) =>
                spot.x == (shown.length == 1 ? 0.5 : selected.toDouble()),
            getDotPainter: (spot, percent, bar, i) => FlDotCirclePainter(
              radius: 5,
              color: colors.primary,
              strokeWidth: 2,
              strokeColor: colors.surface,
            ),
          ),
        ),
      ],
    ),
    duration: Duration.zero,
  );
}
