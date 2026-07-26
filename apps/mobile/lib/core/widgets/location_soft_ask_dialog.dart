// QYENOS — Location Widgets: LocationSoftAskDialog
// Loop 116: Reusable soft-ask dialog explaining why location is needed before prompting OS permission.

import 'package:flutter/material.dart';
import 'package:qyenos/core/services/location_permission_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';

class LocationSoftAskDialog extends StatelessWidget {
  const LocationSoftAskDialog({
    super.key,
    required this.reason,
    required this.permissionStatus,
    required this.onContinue,
    required this.onOpenSettings,
  });

  final String reason;
  final QyLocationPermissionStatus permissionStatus;
  final VoidCallback onContinue;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final isDeniedForever = permissionStatus == QyLocationPermissionStatus.deniedForever;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: QyRadius.lgAll),
      title: Row(
        children: [
          const Icon(Icons.location_on, color: QyColors.primary700),
          const SizedBox(width: QySpacing.sm),
          Text('Location Access', style: QyTextStyles.titleLarge),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            reason,
            style: QyTextStyles.bodyMedium.copyWith(color: QyColors.neutral800),
          ),
          const SizedBox(height: QySpacing.md),
          Text(
            isDeniedForever
                ? 'Location permissions are currently blocked by system settings. Please enable location permissions in App Settings to proceed.'
                : 'QYENOS uses your location to pinpoint your farm boundaries, match regional weather forecasts, and calculate buyer proximity.',
            style: QyTextStyles.bodySmall.copyWith(color: QyColors.neutral600),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel / Manual Entry'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: QyColors.primary700),
          onPressed: () {
            Navigator.of(context).pop(true);
            if (isDeniedForever) {
              onOpenSettings();
            } else {
              onContinue();
            }
          },
          child: Text(isDeniedForever ? 'Open Settings' : 'Allow Access'),
        ),
      ],
    );
  }
}
