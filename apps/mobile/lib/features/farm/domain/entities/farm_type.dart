// QYENOS — Farm Domain: FarmType Taxonomy
// Loop 092: Formalized taxonomy for farm/farmer types across all modules.

enum FarmType {
  smallholder,
  commercial,
  greenhouse,
  livestock,
}

extension FarmTypeX on FarmType {
  String get displayName {
    switch (this) {
      case FarmType.smallholder:
        return 'Smallholder Farm';
      case FarmType.commercial:
        return 'Commercial Farm';
      case FarmType.greenhouse:
        return 'Greenhouse / Controlled Env';
      case FarmType.livestock:
        return 'Livestock & Poultry';
    }
  }

  String get description {
    switch (this) {
      case FarmType.smallholder:
        return 'Typically < 5 hectares, family or small community plot';
      case FarmType.commercial:
        return 'Large scale production (5+ hectares), mechanized operations';
      case FarmType.greenhouse:
        return 'High-tech climate-controlled vegetable & crop farming';
      case FarmType.livestock:
        return 'Cattle, poultry, goat, fish farming or mixed animal production';
    }
  }

  String get defaultUnit => 'hectares';
}
