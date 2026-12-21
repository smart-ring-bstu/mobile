import 'package:flutter/material.dart';

import '../../l10n/generated/app_strings.dart';
import '../family/family_controller.dart';
import 'ring_status_text.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key, required this.family});
  final FamilyController family;
  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  String name = '', role = 'other';
  bool failed = false;
  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.add)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            autofocus: true,
            decoration: InputDecoration(
              labelText: s.name,
              errorMaxLines: 3,
              errorText: failed
                  ? (name.characters.length < 2 || name.characters.length > 40
                        ? s.invalid
                        : s.limit)
                  : null,
            ),
            onChanged: (v) => setState(() {
              name = v.trim();
              failed = false;
            }),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: role,
            decoration: InputDecoration(labelText: s.role),
            items: [
              for (final v in [
                'other',
                'mother',
                'father',
                'son',
                'daughter',
                'husband',
                'wife',
                'grandmother',
                'grandfather',
                'brother',
                'sister',
              ])
                DropdownMenuItem(value: v, child: Text(roleText(s, v))),
            ],
            onChanged: (v) => role = v ?? role,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () {
              if (widget.family.addMember(name: name, relation: role)) {
                Navigator.pop(context);
              } else {
                setState(() => failed = true);
              }
            },
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}
