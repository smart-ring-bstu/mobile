import 'json_fields.dart';
import 'ring_device.dart';

class FamilyMember {
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'relation': relation,
    'ring': ring?.toJson(),
  };
  factory FamilyMember.fromJson(Map<String, dynamic> j) {
    return FamilyMember(
      id: field(j, 'id'),
      name: field(j, 'name'),
      relation: field(j, 'relation'),
      ring: j['ring'] == null
          ? null
          : RingDevice.fromJson(j['ring'] as Map<String, dynamic>),
    );
  }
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
