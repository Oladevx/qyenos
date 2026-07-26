// QYENOS — Buyer Presentation Screens: BuyerTeamManagementScreen
// Loop 114: Multi-user business account team management and invite flow.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/buyer/domain/entities/buyer_team_member.dart';
import 'package:qyenos/features/buyer/presentation/providers/buyer_providers.dart';

class BuyerTeamManagementScreen extends ConsumerStatefulWidget {
  const BuyerTeamManagementScreen({super.key});

  @override
  ConsumerState<BuyerTeamManagementScreen> createState() => _BuyerTeamManagementScreenState();
}

class _BuyerTeamManagementScreenState extends ConsumerState<BuyerTeamManagementScreen> {
  final _phoneController = TextEditingController();
  final _nameController = TextEditingController();
  TeamRole _selectedRole = TeamRole.manager;

  @override
  void dispose() {
    _phoneController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _showInviteDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Invite Team Member'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Colleague Name',
                hintText: 'e.g. John Doe',
              ),
            ),
            const SizedBox(height: QySpacing.md),
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number / Email',
                hintText: 'e.g. +2348012345678',
              ),
            ),
            const SizedBox(height: QySpacing.md),
            DropdownButtonFormField<TeamRole>(
              value: _selectedRole,
              decoration: const InputDecoration(labelText: 'Permission Role'),
              items: TeamRole.values.map((r) {
                return DropdownMenuItem(
                  value: r,
                  child: Text(r.displayName),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) setState(() => _selectedRole = val);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (_nameController.text.trim().isEmpty) return;
              final newMember = BuyerTeamMember(
                memberUid: 'user-${DateTime.now().millisecondsSinceEpoch}',
                displayName: _nameController.text.trim(),
                emailOrPhone: _phoneController.text.trim(),
                role: _selectedRole,
                addedAt: DateTime.now(),
              );
              ref.read(buyerTeamMembersProvider.notifier).addMember(newMember);
              _nameController.clear();
              _phoneController.clear();
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Team invite sent successfully')),
              );
            },
            child: const Text('Send Invite'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final membersAsync = ref.watch(buyerTeamMembersProvider);
    final members = membersAsync.value ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Team Roster'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(QySpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Procurement Team Access',
                style: QyTextStyles.headlineSmall.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: QySpacing.xs),
              Text(
                'Invite colleagues to manage demand postings and contracts on behalf of your business.',
                style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral600),
              ),
              const SizedBox(height: QySpacing.xl),
              Expanded(
                child: members.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.people_outline, size: 56, color: QyColors.neutral400),
                            const SizedBox(height: QySpacing.md),
                            const Text(
                              'No Team Members Added Yet',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: QySpacing.xs),
                            const Text(
                              'Add procurement managers or viewers to share access to this buyer account.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: QyColors.neutral600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: members.length,
                        itemBuilder: (context, index) {
                          final member = members[index];
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                child: Text(member.displayName[0].toUpperCase()),
                              ),
                              title: Text(member.displayName),
                              subtitle: Text('${member.emailOrPhone} • ${member.role.displayName}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.person_remove, color: QyColors.error),
                                onPressed: () {
                                  ref
                                      .read(buyerTeamMembersProvider.notifier)
                                      .removeMember(member.memberUid);
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
              QyButton(
                label: 'Invite Team Member',
                onPressed: _showInviteDialog,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
