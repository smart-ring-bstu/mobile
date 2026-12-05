import 'family_member.dart';

class FamilyAccount {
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
