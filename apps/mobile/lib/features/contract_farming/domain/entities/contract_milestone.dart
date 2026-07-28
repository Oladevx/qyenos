// QYENOS — Contract Farming Domain: ContractMilestone Entity
// Loops 271, 278, 279: Structured milestone with separate deliverable & payment status tracking.

enum DeliverableStatus { pending, completed }
enum PaymentStatus { pending, paid, disputed }

class ContractMilestone {
  const ContractMilestone({
    required this.id,
    required this.description,
    required this.dueDate,
    required this.paymentPercentage,
    this.deliverableStatus = DeliverableStatus.pending,
    this.paymentStatus = PaymentStatus.pending,
    this.completedAt,
    this.paidAt,
  });

  final String id;
  final String description;
  final DateTime dueDate;
  final double paymentPercentage;
  final DeliverableStatus deliverableStatus;
  final PaymentStatus paymentStatus;
  final DateTime? completedAt;
  final DateTime? paidAt;

  bool get isDeliverableComplete => deliverableStatus == DeliverableStatus.completed;
  bool get isPaid => paymentStatus == PaymentStatus.paid;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'paymentPercentage': paymentPercentage,
      'deliverableStatus': deliverableStatus.name,
      'paymentStatus': paymentStatus.name,
      'completedAt': completedAt?.toIso8601String(),
      'paidAt': paidAt?.toIso8601String(),
    };
  }

  factory ContractMilestone.fromMap(Map<String, dynamic> map) {
    return ContractMilestone(
      id: map['id'] as String? ?? 'm1',
      description: map['description'] as String? ?? 'Milestone',
      dueDate: DateTime.tryParse(map['dueDate'] as String? ?? '') ?? DateTime.now(),
      paymentPercentage: (map['paymentPercentage'] as num?)?.toDouble() ?? 0.0,
      deliverableStatus: DeliverableStatus.values.firstWhere(
        (e) => e.name == map['deliverableStatus'],
        orElse: () => DeliverableStatus.pending,
      ),
      paymentStatus: PaymentStatus.values.firstWhere(
        (e) => e.name == map['paymentStatus'],
        orElse: () => PaymentStatus.pending,
      ),
      completedAt: DateTime.tryParse(map['completedAt'] as String? ?? ''),
      paidAt: DateTime.tryParse(map['paidAt'] as String? ?? ''),
    );
  }
}
