// QYENOS — Contract Farming Presentation: ContractCreationScreen
// Loops 272, 275, 276, 278: Contract proposal & application creation screen with template selector and milestone sum editor.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:qyenos/core/services/analytics_service.dart';
import 'package:qyenos/core/theme/app_text_styles.dart';
import 'package:qyenos/core/theme/design_tokens.dart';
import 'package:qyenos/core/widgets/qy_button.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_milestone.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract_template.dart';
import 'package:qyenos/features/contract_farming/presentation/providers/contract_providers.dart';
import 'package:qyenos/features/contract_farming/presentation/widgets/milestone_list_editor.dart';
import 'package:qyenos/features/contract_farming/presentation/widgets/template_selector.dart';

class ContractCreationScreen extends ConsumerStatefulWidget {
  const ContractCreationScreen({
    super.key,
    required this.farmId,
    this.targetFarmerUid,
    this.targetBuyerUid,
    this.isFarmerInitiated = false,
  });

  final String farmId;
  final String? targetFarmerUid;
  final String? targetBuyerUid;
  final bool isFarmerInitiated;

  @override
  ConsumerState<ContractCreationScreen> createState() => _ContractCreationScreenState();
}

class _ContractCreationScreenState extends ConsumerState<ContractCreationScreen> {
  final AnalyticsService _analytics = AnalyticsService();
  final _formKey = GlobalKey<FormState>();

  late String _cropName;
  late TextEditingController _quantityController;
  late TextEditingController _priceController;
  List<ContractMilestone> _milestones = kSeededContractTemplates.first.defaultMilestones;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _cropName = 'Yellow Maize';
    _quantityController = TextEditingController(text: '5000');
    _priceController = TextEditingController(text: '190');
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  double get _totalPercentage =>
      _milestones.fold(0.0, (sum, m) => sum + m.paymentPercentage);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isFarmerInitiated ? 'Apply for Contract Farming' : 'Propose Contract Agreement'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(QySpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Template Selector (Loop 275)
              TemplateSelector(
                onTemplateSelected: (template) {
                  setState(() {
                    _milestones = List<ContractMilestone>.from(template.defaultMilestones);
                  });
                  _analytics.logEvent(AnalyticsEvent.contractProposed);
                },
              ),
              const SizedBox(height: QySpacing.lg),

              // Crop Name
              Text('Crop Name', style: QyTextStyles.labelLarge),
              const SizedBox(height: QySpacing.xs),
              TextFormField(
                initialValue: _cropName,
                decoration: const InputDecoration(hintText: 'e.g. Yellow Maize'),
                validator: (val) => val == null || val.isEmpty ? 'Crop name required' : null,
                onChanged: (val) => setState(() => _cropName = val),
              ),
              const SizedBox(height: QySpacing.lg),

              // Quantity & Price
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Quantity (kg)', style: QyTextStyles.labelLarge),
                        const SizedBox(height: QySpacing.xs),
                        TextFormField(
                          controller: _quantityController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '5000'),
                          validator: (val) => (double.tryParse(val ?? '') ?? 0) <= 0 ? 'Invalid qty' : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: QySpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Price (NGN/kg)', style: QyTextStyles.labelLarge),
                        const SizedBox(height: QySpacing.xs),
                        TextFormField(
                          controller: _priceController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: '190'),
                          validator: (val) => (double.tryParse(val ?? '') ?? 0) <= 0 ? 'Invalid price' : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: QySpacing.xl),

              // Milestone List Editor (Loop 278)
              MilestoneListEditor(
                milestones: _milestones,
                onMilestonesChanged: (updated) => setState(() => _milestones = updated),
              ),
              const SizedBox(height: QySpacing.xxl),

              // Submit Action
              QyButton(
                label: widget.isFarmerInitiated ? 'Submit Contract Application' : 'Propose Formal Contract',
                isLoading: _isLoading,
                onPressed: _submitContract,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitContract() async {
    if (!_formKey.currentState!.validate()) return;

    if ((_totalPercentage - 100.0).abs() > 0.01) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Milestone payment percentages must sum to 100% before proposing.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final contractId = 'contract_${DateTime.now().millisecondsSinceEpoch}';
      final contract = Contract(
        contractId: contractId,
        buyerUid: widget.targetBuyerUid ?? 'dev-authenticated-user',
        farmerUid: widget.targetFarmerUid ?? 'farmer_001',
        farmId: widget.farmId,
        cropId: 'maize',
        cropName: _cropName,
        quantityKg: double.parse(_quantityController.text.trim()),
        pricePerKg: double.parse(_priceController.text.trim()),
        milestones: _milestones,
        status: ContractStatus.proposed,
        initiatedBy: widget.isFarmerInitiated ? ContractInitiatedBy.farmer : ContractInitiatedBy.buyer,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final repo = ref.read(contractRepoProvider);
      await repo.createContract(contract);

      if (widget.isFarmerInitiated) {
        _analytics.logEvent(AnalyticsEvent.contractAppliedByFarmer);
      } else {
        _analytics.logEvent(AnalyticsEvent.contractProposed);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Contract agreement proposal sent live!')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit contract: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
}
