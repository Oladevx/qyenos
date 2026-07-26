// QYENOS — Buyer Domain: BuyerTeamMember & TeamInvite Entities
// Loop 114: Multi-user business accounts data models and permission tiers.

import 'package:equatable/equatable.dart';

enum TeamRole { owner, manager, viewer }

extension TeamRoleX on TeamRole {
  String get displayName {
    switch (this) {
      case TeamRole.owner:
        return 'Business Owner';
      case TeamRole.manager:
        return 'Procurement Manager';
      case TeamRole.viewer:
        return 'Roster Viewer';
    }
  }
}

enum InviteStatus { pending, accepted, declined, expired }

class BuyerTeamMember extends Equatable {
  const BuyerTeamMember({
    required this.memberUid,
    required this.displayName,
    required this.emailOrPhone,
    required this.role,
    required this.addedAt,
  });

  final String memberUid;
  final String displayName;
  final String emailOrPhone;
  final TeamRole role;
  final DateTime addedAt;

  Map<String, dynamic> toMap() {
    return {
      'memberUid': memberUid,
      'displayName': displayName,
      'emailOrPhone': emailOrPhone,
      'role': role.name,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory BuyerTeamMember.fromMap(Map<String, dynamic> map, String memberUid) {
    return BuyerTeamMember(
      memberUid: memberUid,
      displayName: (map['displayName'] as String?) ?? 'Team Member',
      emailOrPhone: (map['emailOrPhone'] as String?) ?? '',
      role: TeamRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => TeamRole.viewer,
      ),
      addedAt: DateTime.tryParse(map['addedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [memberUid, displayName, emailOrPhone, role, addedAt];
}

class TeamInvite extends Equatable {
  const TeamInvite({
    required this.id,
    required this.businessUid,
    required this.businessName,
    required this.invitedPhoneOrUid,
    required this.role,
    this.status = InviteStatus.pending,
    required this.createdAt,
  });

  final String id;
  final String businessUid;
  final String businessName;
  final String invitedPhoneOrUid;
  final TeamRole role;
  final InviteStatus status;
  final DateTime createdAt;

  Map<String, dynamic> toMap() {
    return {
      'businessUid': businessUid,
      'businessName': businessName,
      'invitedPhoneOrUid': invitedPhoneOrUid,
      'role': role.name,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TeamInvite.fromMap(Map<String, dynamic> map, String id) {
    return TeamInvite(
      id: id,
      businessUid: (map['businessUid'] as String?) ?? '',
      businessName: (map['businessName'] as String?) ?? 'Business',
      invitedPhoneOrUid: (map['invitedPhoneOrUid'] as String?) ?? '',
      role: TeamRole.values.firstWhere(
        (e) => e.name == map['role'],
        orElse: () => TeamRole.viewer,
      ),
      status: InviteStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => InviteStatus.pending,
      ),
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, businessUid, businessName, invitedPhoneOrUid, role, status, createdAt];
}
