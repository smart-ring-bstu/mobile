import 'ring_device.dart';

class FamilyMember {
  final String id;
  final String name;
  final String relation;
  final RingDevice? ring;

  const FamilyMember({
    required this.id,
    required this.name,
    required this.relation,
    this.ring,
  });

  FamilyMember copyWith({required RingDevice? ring}) {
    return FamilyMember(id: id, name: name, relation: relation, ring: ring);
  }
}
