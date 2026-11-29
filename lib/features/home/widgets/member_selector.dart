import 'package:flutter/material.dart';

import '../../../core/models/family_member.dart';

class MemberSelector extends StatelessWidget {
  final FamilyMember member;
  final List<FamilyMember> familyMembers;
  final String selectedMemberId;
  final ValueChanged<String?> onChanged;

  const MemberSelector({
    super.key,
    required this.member,
    required this.familyMembers,
    required this.selectedMemberId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE5E9FF),
            child: Icon(
              Icons.person,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  member.relation,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          DropdownButton<String>(
            value: selectedMemberId,
            underline: const SizedBox(),
            icon: const Icon(Icons.keyboard_arrow_down),
            items: familyMembers.map((item) {
              return DropdownMenuItem(
                value: item.id,
                child: Text(item.name),
              );
            }).toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}