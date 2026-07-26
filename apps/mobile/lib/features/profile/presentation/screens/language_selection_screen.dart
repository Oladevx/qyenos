// QYENOS — Profile Presentation Screens: LanguageSelectionScreen
// Loop 061: Language preference setting screen with 5 supported locales.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/di/app_providers.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/profile/presentation/providers/profile_provider.dart';

class LanguageSelectionScreen extends ConsumerWidget {
  const LanguageSelectionScreen({super.key});

  static const _supportedLanguages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'pcm', 'name': 'Nigerian Pidgin', 'native': 'Naija Pidgin'},
    {'code': 'ha', 'name': 'Hausa', 'native': 'Harshen Hausa'},
    {'code': 'yo', 'name': 'Yoruba', 'native': 'Èdè Yorùbá'},
    {'code': 'ig', 'name': 'Igbo', 'native': 'Asụsụ Igbo'},
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Language / Èdè / Harshe')),
      body: ListView.separated(
        padding: const EdgeInsets.all(QySpacing.lg),
        itemCount: _supportedLanguages.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final lang = _supportedLanguages[index];
          final isSelected = currentLocale.languageCode == lang['code'];

          return ListTile(
            title: Text(
              lang['native']!,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? QyColors.primary900 : QyColors.neutral900,
              ),
            ),
            subtitle: Text(lang['name']!),
            trailing: isSelected
                ? const Icon(Icons.check_circle, color: QyColors.primary700)
                : null,
            onTap: () {
              final code = lang['code']!;
              ref.read(localeProvider.notifier).state = Locale(code);
              ref.read(profileProvider.notifier).setLanguage(code);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('App language changed to ${lang['native']}'),
                  backgroundColor: QyColors.primary800,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
