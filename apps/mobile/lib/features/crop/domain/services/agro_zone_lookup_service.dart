// QYENOS — Crop Domain Services: AgroZoneLookupService
// Loop 143: Agro-ecological zone resolution mapping farm stateName to zoneCode.

class AgroZoneLookupService {
  static const Map<String, String> _stateToZoneMap = {
    'Kano': 'sudan_savanna',
    'Katsina': 'sudan_savanna',
    'Sokoto': 'sudan_savanna',
    'Borno': 'sudan_savanna',
    'Kaduna': 'guinea_savanna',
    'Niger': 'guinea_savanna',
    'FCT Abuja': 'guinea_savanna',
    'Plateau': 'guinea_savanna',
    'Oyo': 'derived_savanna',
    'Ogun': 'derived_savanna',
    'Edo': 'rainforest',
    'Rivers': 'rainforest',
    'Cross River': 'rainforest',
  };

  static String resolveZoneForState(String? stateName) {
    if (stateName == null || stateName.isEmpty) return 'guinea_savanna'; // default fallback
    return _stateToZoneMap[stateName] ?? 'guinea_savanna';
  }
}
