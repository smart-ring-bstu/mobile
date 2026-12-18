import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/report_fixture.dart';

import 'package:smart_ring/core/widgets/trend_chart.dart';

void main() {
  testWidgets('S5 empty, one, endpoints, tap, drag and RTL', (t) async {
    Future<void> show(int n, {bool rtl = false}) async {
      await t.pumpWidget(
        localized(
          Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: TrendChart(
              key: ValueKey((n, rtl)),
              emptyLabel: 'empty',
              points: [
                for (var i = n - 1; i >= 0; i--)
                  ChartPoint(
                    time: now.add(Duration(minutes: i)),
                    value: i,
                  ),
              ],
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    await show(0);
    expect(find.byType(LineChart), findsNothing);
    expect(find.text('empty'), findsOneWidget);
    await show(1);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.textContaining('· 0'), findsOneWidget);
    for (final rtl in [false, true]) {
      await show(720, rtl: rtl);
      final spots = t
          .widget<LineChart>(find.byType(LineChart))
          .data
          .lineBarsData
          .single
          .spots;
      expect(spots, hasLength(24));
      expect(spots.first.y, rtl ? 719 : 0);
      expect(spots.last.y, rtl ? 0 : 719);
      expect(find.textContaining('· 719'), findsOneWidget);
      final rect = t.getRect(find.byType(TrendChart));
      final start = Offset(
        rtl ? rect.right - 10 : rect.left + 10,
        rect.center.dy,
      );
      await t.tapAt(start);
      await t.pump();
      expect(find.textContaining('· 0'), findsOneWidget);
      await t.dragFrom(start, Offset((rtl ? -1 : 1) * (rect.width - 20), 0));
      await t.pump();
      expect(find.textContaining('· 719'), findsOneWidget);
    }
  });
}
