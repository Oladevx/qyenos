// QYENOS — Farm Data Utils: FarmCsvExporter
// Loop 097: Client-side CSV generation with proper RFC-4180 escaping for farm records.

import 'package:qyenos/features/farm/domain/entities/farm.dart';

class FarmCsvExporter {
  /// Converts a list of farms into a RFC-4180 compliant CSV string.
  /// Correctly handles special characters like double quotes, commas, and line breaks.
  static String generateCsv(List<Farm> farms) {
    final buffer = StringBuffer();
    // CSV Header
    buffer.writeln('ID,Name,Type,Latitude,Longitude,SizeHectares,Geohash,CountryCode');

    for (final farm in farms) {
      final escapedId = _escapeCsvField(farm.id);
      final escapedName = _escapeCsvField(farm.name);
      final escapedType = _escapeCsvField(farm.type.name);
      final lat = farm.lat.toString();
      final lng = farm.lng.toString();
      final size = farm.sizeHectares.toString();
      final geohash = _escapeCsvField(farm.geohash);
      final country = _escapeCsvField(farm.countryCode);

      buffer.writeln('$escapedId,$escapedName,$escapedType,$lat,$lng,$size,$geohash,$country');
    }

    return buffer.toString();
  }

  /// RFC-4180 field escaping rules:
  /// 1. If field contains double quotes, commas, or newlines, enclose in double quotes.
  /// 2. Double quotes inside field are escaped by doubling them (" -> "").
  static String _escapeCsvField(String field) {
    if (field.contains('"') || field.contains(',') || field.contains('\n') || field.contains('\r')) {
      final escaped = field.replaceAll('"', '""');
      return '"$escaped"';
    }
    return field;
  }
}
