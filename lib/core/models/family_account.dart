import 'json_fields.dart';
import 'family_member.dart';

class FamilyAccount {
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'ownerId': ownerId,
    'ownerName': members.where((v) => v.id == ownerId).firstOrNull?.name,
    'members': members.map((v) => v.toJson()).toList(),
  };
  factory FamilyAccount.fromJson(Map<String, dynamic> j) {
    final ids = <String>{};
    final members = records(
      j['members'],
      FamilyMember.fromJson,
    ).where((v) => ids.add(v.id)).toList();
    final owner =
        j['ownerId'] ??
        members
            .where((v) => v.relation == 'owner' && v.name == j['ownerName'])
            .firstOrNull
            ?.id;
    if (owner is! String || !ids.contains(owner)) {
      throw const FormatException('ownerId');
    }
    return FamilyAccount(
      id: field(j, 'id'),
      name: j['name'] == null ? field(j, 'ownerName') : field(j, 'name'),
      ownerId: owner,
      members: members,
    );
  }
  final String id;
  final String name;
  final String ownerId;
  final List<FamilyMember> members;

  FamilyAccount({
    required this.id,
    required this.name,
    required this.ownerId,
    required List<FamilyMember> members,
  }) : members = List.unmodifiable(members);
}
