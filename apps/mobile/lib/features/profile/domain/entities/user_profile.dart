// QYENOS — Profile Domain: UserProfile Entity
// Loop 056: Common profile entity for all user roles.

import 'package:equatable/equatable.dart';

enum VerificationStatus { unverified, pending, verified, rejected }

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    this.displayName,
    this.bio,
    this.photoUrl,
    this.thumbnailUrl,
    this.languagePreference = 'en',
    this.country = 'NG',
    this.state,
    this.verificationStatus = VerificationStatus.unverified,
    this.verificationReason,
    this.warningCount = 0,
    this.isSuspended = false,
    this.createdAt,
    this.updatedAt,
  });

  final String uid;
  final String? displayName;
  final String? bio;
  final String? photoUrl;
  final String? thumbnailUrl;
  final String languagePreference;
  final String country;
  final String? state;
  final VerificationStatus verificationStatus;
  final String? verificationReason;
  final int warningCount;
  final bool isSuspended;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  UserProfile copyWith({
    String? uid,
    String? displayName,
    String? bio,
    String? photoUrl,
    String? thumbnailUrl,
    String? languagePreference,
    String? country,
    String? state,
    VerificationStatus? verificationStatus,
    String? verificationReason,
    int? warningCount,
    bool? isSuspended,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      languagePreference: languagePreference ?? this.languagePreference,
      country: country ?? this.country,
      state: state ?? this.state,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationReason: verificationReason ?? this.verificationReason,
      warningCount: warningCount ?? this.warningCount,
      isSuspended: isSuspended ?? this.isSuspended,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'displayName': displayName,
      'bio': bio,
      'photoUrl': photoUrl,
      'thumbnailUrl': thumbnailUrl,
      'languagePreference': languagePreference,
      'country': country,
      'state': state,
      'verification': {
        'status': verificationStatus.name,
        'reason': verificationReason,
      },
      'moderationFlags': {
        'warningCount': warningCount,
        'isSuspended': isSuspended,
      },
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map, String uid) {
    final verificationMap = map['verification'] as Map<String, dynamic>?;
    final statusStr = verificationMap?['status'] as String? ?? 'unverified';

    final modMap = map['moderationFlags'] as Map<String, dynamic>?;

    return UserProfile(
      uid: uid,
      displayName: map['displayName'] as String?,
      bio: map['bio'] as String?,
      photoUrl: map['photoUrl'] as String?,
      thumbnailUrl: map['thumbnailUrl'] as String?,
      languagePreference: map['languagePreference'] as String? ?? 'en',
      country: map['country'] as String? ?? 'NG',
      state: map['state'] as String?,
      verificationStatus: VerificationStatus.values.firstWhere(
        (e) => e.name == statusStr,
        orElse: () => VerificationStatus.unverified,
      ),
      verificationReason: verificationMap?['reason'] as String?,
      warningCount: (modMap?['warningCount'] as num?)?.toInt() ?? 0,
      isSuspended: modMap?['isSuspended'] as bool? ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString())
          : null,
      updatedAt: map['updatedAt'] != null
          ? DateTime.tryParse(map['updatedAt'].toString())
          : null,
    );
  }

  @override
  List<Object?> get props => [
        uid,
        displayName,
        bio,
        photoUrl,
        thumbnailUrl,
        languagePreference,
        country,
        state,
        verificationStatus,
        verificationReason,
        warningCount,
        isSuspended,
        createdAt,
        updatedAt,
      ];
}
