// QYENOS — Contract Farming Presentation: TemplateSelector
// Loop 275: Seeded template selector widget pre-filling contract creation form.

import 'package:flutter/material.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_template.dart';

class TemplateSelector extends StatelessWidget {
  const TemplateSelector({
    super.key,
    required this.onTemplateSelected,
  });

  final ValueChanged<ContractTemplate> onTemplateSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Start From a Template (Optional)', style: QyTextStyles.labelLarge),
        const SizedBox(height: QySpacing.xs),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kSeededContractTemplates.length,
            separatorBuilder: (_, __) => const SizedBox(width: QySpacing.sm),
            itemBuilder: (ctx, i) {
              final t = kSeededContractTemplates[i];
              return InkWell(
                onTap: () => onTemplateSelected(t),
                borderRadius: QyRadius.mdAll,
                child: Container(
                  width: 200,
                  padding: const EdgeInsets.all(QySpacing.md),
                  decoration: BoxDecoration(
                    color: QyColors.primary50,
                    borderRadius: QyRadius.mdAll,
                    border: Border.all(color: QyColors.primary200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(t.name, style: QyTextStyles.labelMedium.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 2),
                      Text(t.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: QyTextStyles.bodySmall),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
