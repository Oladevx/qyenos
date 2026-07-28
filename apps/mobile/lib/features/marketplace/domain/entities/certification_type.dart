// QYENOS — Marketplace Domain: CertificationType Entity
// Loop 255: Structured certification reference taxonomy.

class CertificationType {
  const CertificationType({
    required this.id,
    required this.displayName,
    required this.description,
  });

  final String id;
  final String displayName;
  final String description;
}

const List<CertificationType> kSupportedCertifications = [
  CertificationType(
    id: 'organic',
    displayName: 'Organic Certified',
    description: 'Produced without synthetic pesticides or chemical fertilizers.',
  ),
  CertificationType(
    id: 'gap_certified',
    displayName: 'Good Agricultural Practice (GAP)',
    description: 'Meets national safety and hygiene standards for produce.',
  ),
  CertificationType(
    id: 'pesticide_free',
    displayName: 'Pesticide Free',
    description: 'Grown without chemical pesticide spray during cultivation.',
  ),
  CertificationType(
    id: 'fair_trade',
    displayName: 'Fair Trade Sourced',
    description: 'Ensures equitable wages and community sustainability.',
  ),
];
