import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ring/features/ring/ring_simulator.dart';

import 'support/report_fixture.dart';

class ZeroRandom implements Random {
  @override
  int nextInt(int max) => 0;
  @override
  bool nextBool() => false;
  @override
  double nextDouble() => 0;
}

void main() {
  testWidgets('S4 tick, recovery, charging and disposal', (t) async {
    final family = fixture();
    final disabled = RingSimulator(family: family, enabled: false)..start();
    await t.pump(const Duration(seconds: 5));
    expect(family.historyFor('1'), hasLength(119));
    disabled.dispose();
    final sim = RingSimulator(family: family, random: ZeroRandom())
      ..start()
      ..start();
    family.changeBattery('2', -63);
    family.setConnection('3', false);
    await t.pump(const Duration(seconds: 5));
    expect(family.selectedMember.ring!.batteryLevel, 84);
    expect(family.memberById('2').ring!.isConnected, false);
    expect(family.historyFor('3'), hasLength(119));
    await t.pump(const Duration(seconds: 55));
    expect(family.memberById('2').ring!.batteryLevel, 4);
    expect(family.selectedMember.ring!.isConnected, false);
    await t.pump(const Duration(seconds: 5));
    expect(family.selectedMember.ring!.isConnected, true);
    sim.dispose();
    sim.start();
    final before = family.historyFor('1').length;
    await t.pump(const Duration(seconds: 10));
    expect(family.historyFor('1'), hasLength(before));
    family.dispose();
  });
}
