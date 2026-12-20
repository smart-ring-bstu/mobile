import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/core/data/app_database.dart';
import 'package:smart_ring/core/data/drift_store.dart';
import 'package:smart_ring/core/data/mock_family.dart';
import 'package:smart_ring/core/data/monitoring_gateway.dart';
import 'package:smart_ring/core/models/heart_rate_measurement.dart';
import 'package:smart_ring/core/models/monitoring_profile.dart';
import 'package:smart_ring/core/models/pulse_baseline.dart';
import 'package:smart_ring/features/family/family_controller.dart';
import 'package:smart_ring/features/ring/ring_simulator.dart';
import 'package:smart_ring/features/ring/ring_screen.dart';

import 'support/report_fixture.dart';

class Spy implements AnalysisGateway {
  final calls = <Payload>[];
  bool fail = false;
  @override
  Future<Payload> send(Payload request) async {
    calls.add(request);
    if (fail) return {};
    return {'message': 'test reply'};
  }
}

FamilyController sample(Spy spy, DateTime Function() clock) {
  final mock = MockFamily(now);
  return FamilyController(
    account: mock.account,
    measurements: mock.measurements,
    analysis: spy,
    clock: clock,
  );
}

void main() {
  test(
    'phone emulator requires a connected, worn ring with a pulse signal',
    () async {
      final f = fixture();
      addTearDown(f.dispose);
      f.setWorn('2', false);
      expect(await f.fetchPhoneReading('2'), false);
      f.setWorn('2', true);
      f.setSignal('2', false);
      expect(await f.fetchPhoneReading('2'), false);
      f.setSignal('2', true);
      f.setConnection('2', false);
      expect(await f.fetchPhoneReading('2'), false);
      expect(f.historyFor('2'), hasLength(119));
    },
  );

  test(
    'Binding is unique, survives replacement, and preserves member data',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final store = DriftStore(db), f = fixture();
      addTearDown(f.dispose);
      await store.saveFamily(f.toSnapshot());
      expect(
        f.bindRing('1', ringId: 'RING-2', phoneId: 'p1'),
        BindingResult.conflict,
      );
      expect(
        f.bindRing('1', ringId: 'ring-1', phoneId: 'p2'),
        BindingResult.conflict,
      );
      expect(
        f.bindRing('1', ringId: ' ', phoneId: 'p2'),
        BindingResult.invalid,
      );
      expect(
        f.bindRing('1', ringId: ' new ', phoneId: ' p1 '),
        BindingResult.bound,
      );
      expect(
        f.bindRing('2', ringId: 'new', phoneId: 'p2'),
        BindingResult.conflict,
      );
      f.updateConditions('1', 'demo', 'details');
      f.simulateDeviation('1', high: true);
      await store.saveFamily(f.toSnapshot());
      final restored = FamilyController.fromSnapshot(
        (await store.loadFamily())!,
        clock: () => now,
      );
      addTearDown(restored.dispose);
      expect(restored.bindingFor('1')!.ringId, 'new');
      expect(restored.bindingFor('1')!.phoneId, 'p1');
      expect(restored.profileFor('1').notifications, 1);
      expect(restored.profileFor('1').conditions, 'demo');
      expect(restored.profileFor('2').conditions, isEmpty);
      expect(restored.historyFor('1'), hasLength(120));
      expect((await db.select(db.devices).get()), hasLength(3));
    },
  );
  test(
    'Only bound phone and unique measurement IDs can update the target profile',
    () async {
      final f = fixture();
      addTearDown(f.dispose);
      PhoneReading reading(RingBinding binding) =>
          PhoneReading(binding: binding, eventId: 'e1', bpm: 73, time: now);
      expect(
        f.receivePhoneReading(
          reading(
            const RingBinding(
              memberId: '2',
              phoneId: 'wrong',
              ringId: 'ring-2',
            ),
          ),
        ),
        false,
      );
      expect(
        f.receivePhoneReading(
          reading(
            const RingBinding(
              memberId: '1',
              phoneId: 'phone-1',
              ringId: 'ring-2',
            ),
          ),
        ),
        false,
      );
      final event = reading(f.bindingFor('2')!);
      expect(f.receivePhoneReading(event), true);
      expect(f.receivePhoneReading(event), false);
      expect(f.historyFor('2').length, 120);
      expect(f.historyFor('1').length, 119);
      f.setInternet('1', false);
      expect(await f.fetchPhoneReading('2'), false);
      f.setInternet('1', true);
      expect(await f.fetchPhoneReading('2'), true);
      expect(f.latestMeasurementOf('2')!.source, MeasurementSource.phone);
    },
  );
  test('Week threshold, median, interpolated percentiles and boundaries', () {
    final points = List.generate(
      11,
      (i) => HeartRateMeasurement(
        memberId: '1',
        bpm: 60 + i,
        measuredAt: now.subtract(Duration(days: i)),
      ),
    );
    expect(PulseBaseline.calculate(points.take(7), now), isNull);
    expect(PulseBaseline.calculate([points.first, points.last], now), isNull);
    final range = PulseBaseline.calculate(points, now)!;
    expect(range.median, 65);
    expect(range.low, 60.5);
    expect(range.high, 69.5);
    expect(range.direction(60), -1);
    expect(range.direction(70), 1);
    expect(range.direction(63), 0);
    const exact = PulseBaseline(65, 60, 70);
    expect(exact.direction(60), 0);
    expect(exact.direction(70), 0);
    final f = fixture();
    addTearDown(f.dispose);
    f.addMember(name: 'New', relation: 'other');
    expect(f.simulateDeviation(f.members.last.id, high: true), false);
  });
  test('Connectivity and pulse availability are independent; interrupted series stops', () {
    final f = fixture();
    addTearDown(f.dispose);
    f.setInternet('1', false);
    expect(f.canMeasure('1'), true);
    expect(f.recordMeasurement('1', 72), true);
    f.setWorn('1', false);
    expect(f.signalFor('1'), PulseSignal.notWorn);
    expect(f.recordMeasurement('1', 73), false);
    f.setWorn('1', true);
    f.setSignal('1', false);
    expect(f.signalFor('1'), PulseSignal.missing);
    expect(f.selectedMember.ring!.isConnected, true);
    expect(f.currentPulse('1'), isNull);
    f.setSignal('1', true);
    expect(f.signalFor('1'), PulseSignal.transmitting);
    f.simulateDeviation('1', high: true);
    expect(f.signalFor('1'), PulseSignal.above);
    f.setConnection('1', false);
    expect(f.signalFor('1'), PulseSignal.bluetoothLost);
    expect(f.alertFor('1'), isNull);
    expect(f.canMeasure('2'), true);
  });
  for (final high in [true, false]) {
    testWidgets('five minute series, request and response high=$high', (
      t,
    ) async {
      final spy = Spy();
      var at = now;
      final f = sample(spy, () => at)..language = 'ru';
      addTearDown(f.dispose);
      final simulator = RingSimulator(family: f, tick: const Duration(hours: 1))
        ..start();
      addTearDown(simulator.dispose);
      f.updateConditions('1', 'example', 'extra');
      f.updateConditions('2', 'other profile', 'private');
      final before = f.baselineFor('1')!;
      expect(f.simulateDeviation('1', high: high), true);
      expect(f.signalFor('1'), high ? PulseSignal.above : PulseSignal.below);
      final alert = f.alertFor('1')!;
      expect(
        f.repeatPulse('1', 71, at.add(const Duration(seconds: 59))),
        false,
      );
      if (!high) f.setInternet('1', false);
      for (var i = 1; i <= 5; i++) {
        expect(spy.calls, isEmpty);
        at = now.add(Duration(minutes: i));
        await t.pump(const Duration(minutes: 1));
        expect(alert.repeats, hasLength(i));
        expect(alert.repeats.last.measuredAt, at);
      }
      if (!high) {
        expect(spy.calls, isEmpty);
        expect(f.resultFor('1').state, Delivery.offline);
        f.setInternet('1', true);
        await t.pump();
      }
      final payload = spy.calls.single;
      expect(payload['type'], high ? 'high' : 'low');
      expect(payload['median'], before.median);
      expect(payload['language'], 'ru');
      expect(payload['conditions'], 'example');
      expect(payload['conditionDetails'], 'extra');
      expect(
        payload['deviation'],
        high ? alert.initial.bpm - before.high : before.low - alert.initial.bpm,
      );
      expect(payload['repeats'], hasLength(5));
      expect(jsonEncode(payload), isNot(contains('temperature')));
      expect(f.resultFor('1').text, 'test reply');
      expect(f.resultFor('2').text, isNull);
      expect(f.historyFor('1'), hasLength(125));
      await f.requestReport('1');
      final report = spy.calls.last;
      expect(report['notificationCount'], 1);
      expect(report['history'], hasLength(125));
      expect(jsonEncode(report), isNot(contains('private')));
      spy.fail = true;
      await f.requestReport('1');
      expect(f.resultFor('1', report: true).state, Delivery.failed);
      simulator.dispose();
    });
  }
  testWidgets('phone repeats use the bound phone and preserve the source', (
    t,
  ) async {
    var at = now;
    final spy = Spy(), f = sample(spy, () => at);
    addTearDown(f.dispose);
    final simulator = RingSimulator(family: f, tick: const Duration(hours: 1))
      ..start();
    addTearDown(simulator.dispose);
    final binding = f.bindingFor('2')!;
    expect(
      f.receivePhoneReading(
        PhoneReading(binding: binding, eventId: 'high', bpm: 110, time: at),
      ),
      true,
    );
    for (var i = 1; i <= 5; i++) {
      at = now.add(Duration(minutes: i));
      await t.pump(const Duration(minutes: 1));
    }
    expect(spy.calls.single['memberId'], '2');
    expect(
      f
          .alertFor('2')!
          .repeats
          .every((v) => v.source == MeasurementSource.phone),
      true,
    );
    expect(f.alertFor('1'), isNull);
    simulator.dispose();
  });
  testWidgets('ring controls separate missing pulse and offline state', (
    t,
  ) async {
    final family = fixture();
    addTearDown(family.dispose);
    await t.pumpWidget(localized(RingScreen(family: family)));
    await t.pumpAndSettle();
    await t.scrollUntilVisible(find.text('Датчик выдаёт пульс'), 200);
    await t.pumpAndSettle();
    await Scrollable.ensureVisible(
      t.element(find.text('Датчик выдаёт пульс')),
      alignment: .5,
    );
    await t.pumpAndSettle();
    await t.tap(find.text('Датчик выдаёт пульс'));
    await t.pumpAndSettle();
    expect(family.signalFor('1'), PulseSignal.missing);
    await t.ensureVisible(find.text('Интернет на телефоне'));
    await t.pumpAndSettle();
    await t.tap(find.text('Интернет на телефоне'));
    await t.pumpAndSettle();
    expect(family.hasInternet('1'), false);
    expect(family.selectedMember.ring!.isConnected, true);
  });
}
