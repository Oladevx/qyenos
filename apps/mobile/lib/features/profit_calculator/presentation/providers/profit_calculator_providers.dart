// QYENOS — Profit Calculator Presentation: Providers
// Loop 227, 231, 235: State management for profit calculator form, live calculation, and saved scenarios.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/crop/domain/entities/crop.dart';
import 'package:qyenos/features/profit_calculator/data/repositories/firestore_profit_calculator_repository.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/cost_breakdown.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/profit_calculator_input.dart';
import 'package:qyenos/features/profit_calculator/domain/entities/saved_profit_scenario.dart';
import 'package:qyenos/features/profit_calculator/domain/services/client_profitability_calculator.dart';

final profitCalculatorRepoProvider = Provider<FirestoreProfitCalculatorRepository>((ref) {
  return FirestoreProfitCalculatorRepository();
});

final allCropsProvider = FutureProvider<List<Crop>>((ref) async {
  return const [
    Crop(id: 'maize', name: 'Maize (Yellow)', category: 'Staple', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 2500, typicalInputCostPerHectare: 85000, waterRequirement: WaterRequirement.medium, soilPhMin: 5.5, soilPhMax: 7.5),
    Crop(id: 'rice', name: 'Rice (OFADA)', category: 'Staple', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 2800, typicalInputCostPerHectare: 120000, waterRequirement: WaterRequirement.high, soilPhMin: 5.5, soilPhMax: 7.0),
    Crop(id: 'cassava', name: 'Cassava (TME 419)', category: 'Tuber', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 15000, typicalInputCostPerHectare: 60000, waterRequirement: WaterRequirement.low, soilPhMin: 5.5, soilPhMax: 7.0),
    Crop(id: 'yam', name: 'White Yam', category: 'Tuber', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 12000, typicalInputCostPerHectare: 140000, waterRequirement: WaterRequirement.medium, soilPhMin: 5.5, soilPhMax: 6.8),
    Crop(id: 'groundnut', name: 'Groundnut', category: 'Legume', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 1800, typicalInputCostPerHectare: 55000, waterRequirement: WaterRequirement.low, soilPhMin: 5.8, soilPhMax: 7.0),
    Crop(id: 'tomato', name: 'Tomato (Roma)', category: 'Vegetable', imageUrl: '', description: '', commonNames: {}, typicalYieldPerHectare: 20000, typicalInputCostPerHectare: 250000, waterRequirement: WaterRequirement.high, soilPhMin: 6.0, soilPhMax: 7.0),
  ];
});

final costBreakdownProvider =
    FutureProvider.family<CostBreakdown?, String>((ref, cropId) async {
  final repo = ref.watch(profitCalculatorRepoProvider);
  return repo.getCostBreakdown(cropId);
});

final savedScenariosProvider =
    FutureProvider.family<List<SavedProfitScenario>, String>((ref, farmId) async {
  final repo = ref.watch(profitCalculatorRepoProvider);
  return repo.getSavedScenarios(farmId);
});

class ProfitCalculatorState {
  const ProfitCalculatorState({
    required this.input,
    this.selectedCrop,
    this.calculationResult,
  });

  final ProfitCalculatorInput input;
  final Crop? selectedCrop;
  final ClientProfitabilityResult? calculationResult;

  ProfitCalculatorState copyWith({
    ProfitCalculatorInput? input,
    Crop? selectedCrop,
    ClientProfitabilityResult? calculationResult,
  }) {
    return ProfitCalculatorState(
      input: input ?? this.input,
      selectedCrop: selectedCrop ?? this.selectedCrop,
      calculationResult: calculationResult ?? this.calculationResult,
    );
  }
}

class ProfitCalculatorNotifier extends StateNotifier<ProfitCalculatorState> {
  ProfitCalculatorNotifier(this.ref, {required String cropId, required double initialHectares})
      : super(ProfitCalculatorState(
          input: ProfitCalculatorInput(
            cropId: cropId,
            farmSizeHectares: initialHectares,
          ),
        ));

  final Ref ref;

  void setCrop(Crop crop) {
    final newInput = state.input.copyWith(cropId: crop.id);
    _recalculate(newInput, crop);
  }

  void updateHectares(double hectares) {
    final newInput = state.input.copyWith(farmSizeHectares: hectares);
    _recalculate(newInput, state.selectedCrop);
  }

  void updateCustomPrice(double? price) {
    final newInput = state.input.copyWith(
      customPricePerKg: price,
      clearPriceOverride: price == null,
    );
    _recalculate(newInput, state.selectedCrop);
  }

  void updateCustomInputCost(double? cost) {
    final newInput = state.input.copyWith(
      customInputCostPerHectare: cost,
      clearCostOverride: cost == null,
    );
    _recalculate(newInput, state.selectedCrop);
  }

  void updateTransportCost(double? transportCost) {
    final newInput = state.input.copyWith(customTransportCost: transportCost);
    _recalculate(newInput, state.selectedCrop);
  }

  void updateStorageDays(int days) {
    final newInput = state.input.copyWith(customStorageDurationDays: days);
    _recalculate(newInput, state.selectedCrop);
  }

  void resetToDefaults(Crop crop) {
    final defaultInput = ProfitCalculatorInput(
      cropId: crop.id,
      farmSizeHectares: state.input.farmSizeHectares,
    );
    _recalculate(defaultInput, crop);
  }

  void _recalculate(ProfitCalculatorInput input, Crop? crop) {
    if (crop == null) {
      state = state.copyWith(input: input);
      return;
    }

    final result = ClientProfitabilityCalculator.calculate(
      crop: crop,
      input: input,
    );

    state = state.copyWith(
      input: input,
      selectedCrop: crop,
      calculationResult: result,
    );
  }
}

final profitCalculatorNotifierProvider = StateNotifierProvider.family
    .autoDispose<ProfitCalculatorNotifier, ProfitCalculatorState, ({String cropId, double hectares})>(
        (ref, arg) {
  return ProfitCalculatorNotifier(ref, cropId: arg.cropId, initialHectares: arg.hectares);
});
