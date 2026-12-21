import '../../../l10n/generated/app_strings.dart';
import '../../family/ring_status_text.dart';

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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(child: Text(member.name.characters.first)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<String>(
                    isExpanded: true,
                    value: selectedMemberId,
                    underline: const SizedBox(),
                    items: [
                      for (final v in familyMembers)
                        DropdownMenuItem(
                          value: v.id,
                          child: Text(v.name, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: onChanged,
                  ),
                  Text(roleText(AppStrings.of(context), member.relation)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
