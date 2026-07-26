// QYENOS — Auth Domain: User Roles
// Loop 036: Role enum for participant types.

enum UserRole {
  farmer,
  buyer,
  logistics,
  storageOperator,
  equipmentOwner,
  processor,
  financier,
  government,
  admin,
}

extension UserRoleExtension on UserRole {
  String get id => name;

  String get displayName => switch (this) {
        UserRole.farmer => 'Farmer / Producer',
        UserRole.buyer => 'Buyer / Aggregator',
        UserRole.logistics => 'Logistics Provider',
        UserRole.storageOperator => 'Storage Operator',
        UserRole.equipmentOwner => 'Equipment Owner',
        UserRole.processor => 'Food Processor',
        UserRole.financier => 'Financial Institution',
        UserRole.government => 'Government / Research',
        UserRole.admin => 'Administrator',
      };

  String get description => switch (this) {
        UserRole.farmer => 'Manage crops, get AI recommendations & sell directly to buyers.',
        UserRole.buyer => 'Browse farm produce, place demand requests & connect with farmers.',
        UserRole.logistics => 'Offer transport & delivery services for farm produce.',
        UserRole.storageOperator => 'Provide warehouse & cold storage solutions for harvests.',
        UserRole.equipmentOwner => 'Lease tractors, harvesters & farming equipment.',
        UserRole.processor => 'Source raw agricultural commodities at scale.',
        UserRole.financier => 'Provide agricultural loans, credit & crop insurance.',
        UserRole.government => 'Access regional analytics, yield data & policy insights.',
        UserRole.admin => 'System administration & platform operations.',
      };

  String get iconAsset => switch (this) {
        UserRole.farmer => '🌾',
        UserRole.buyer => '🏪',
        UserRole.logistics => '🚚',
        UserRole.storageOperator => '🏬',
        UserRole.equipmentOwner => '🚜',
        UserRole.processor => '🏭',
        UserRole.financier => '🏦',
        UserRole.government => '📊',
        UserRole.admin => '⚙️',
      };
}
