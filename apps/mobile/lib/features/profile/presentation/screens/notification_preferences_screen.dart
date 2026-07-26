// QYENOS — Profile Presentation Screens: NotificationPreferencesScreen
// Loop 062: Granular push notification category toggles.

import 'package:flutter/material.dart';

import 'package:qyenos/core/theme/design_tokens.dart';

class NotificationPreferencesScreen extends StatefulWidget {
  const NotificationPreferencesScreen({super.key});

  @override
  State<NotificationPreferencesScreen> createState() =>
      _NotificationPreferencesScreenState();
}

class _NotificationPreferencesScreenState
    extends State<NotificationPreferencesScreen> {
  final Map<String, bool> _prefs = {
    'weatherAlerts': true,
    'buyerMatches': true,
    'contractUpdates': true,
    'cropRecommendations': true,
    'marketing': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notification Preferences')),
      body: ListView(
        padding: const EdgeInsets.all(QySpacing.lg),
        children: [
          SwitchListTile(
            title: const Text('Weather & Advisory Alerts'),
            subtitle: const Text('Rainfall warnings, drought & pest alerts'),
            activeTrackColor: QyColors.primary700,
            value: _prefs['weatherAlerts']!,
            onChanged: (v) => setState(() => _prefs['weatherAlerts'] = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Buyer Matches & Demands'),
            subtitle: const Text('New produce demands matching your crops'),
            activeTrackColor: QyColors.primary700,
            value: _prefs['buyerMatches']!,
            onChanged: (v) => setState(() => _prefs['buyerMatches'] = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Contract Updates'),
            subtitle: const Text('Delivery confirmations, payments & sign requests'),
            activeTrackColor: QyColors.primary700,
            value: _prefs['contractUpdates']!,
            onChanged: (v) => setState(() => _prefs['contractUpdates'] = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('AI Crop Recommendations'),
            subtitle: const Text('Personalized yield optimization insights'),
            activeTrackColor: QyColors.primary700,
            value: _prefs['cropRecommendations']!,
            onChanged: (v) => setState(() => _prefs['cropRecommendations'] = v),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Promotions & Platform News'),
            subtitle: const Text('Equipment deals and ecosystem updates'),
            activeTrackColor: QyColors.primary700,
            value: _prefs['marketing']!,
            onChanged: (v) => setState(() => _prefs['marketing'] = v),
          ),
        ],
      ),
    );
  }
}
