// QYENOS — Contract Farming Presentation: ContractProviders
// State providers for contracts, contract evaluations, and user contract portfolios.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qyenos/features/contract_farming/data/repositories/firestore_contract_repository.dart';
import 'package:qyenos/features/contract_farming/domain/entities/contract.dart';

final contractRepoProvider = Provider<FirestoreContractRepository>((ref) {
  return FirestoreContractRepository();
});

final userContractsProvider =
    FutureProvider.family<List<Contract>, String>((ref, uid) async {
  final repo = ref.watch(contractRepoProvider);
  return repo.getContractsForUser(uid);
});

final singleContractProvider =
    FutureProvider.family<Contract?, String>((ref, contractId) async {
  final repo = ref.watch(contractRepoProvider);
  return repo.getContract(contractId);
});
