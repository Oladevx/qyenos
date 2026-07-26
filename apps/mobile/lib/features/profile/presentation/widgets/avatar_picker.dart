// QYENOS — Profile Presentation Widgets: AvatarPicker
// Loops 057 & 059: Avatar picker widget with tap handler and camera/gallery overlay.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class AvatarPicker extends StatelessWidget {
  const AvatarPicker({
    super.key,
    this.photoUrl,
    required this.onTap,
    this.size = 96,
  });

  final String? photoUrl;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          CircleAvatar(
            radius: size / 2,
            backgroundColor: QyColors.primary100,
            backgroundImage:
                photoUrl != null && photoUrl!.isNotEmpty ? NetworkImage(photoUrl!) : null,
            child: photoUrl == null || photoUrl!.isEmpty
                ? Icon(
                    Icons.person,
                    size: size * 0.5,
                    color: QyColors.primary700,
                  )
                : null,
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.all(QySpacing.xs),
              decoration: const BoxDecoration(
                color: QyColors.primary700,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                size: 16,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
