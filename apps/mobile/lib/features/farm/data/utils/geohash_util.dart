// QYENOS — Farm Data Utils: GeohashUtil
// Loop 095: Geohash indexing generator, 8-neighbor boundary lookup, and proximity query utility.

import 'dart:math';

import 'package:qyenos/features/farm/domain/entities/farm.dart';

class GeohashUtil {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  /// Encodes latitude and longitude into a geohash string.
  /// Precision 7 gives ~150m x 150m cell size, optimal for farm-level indexing.
  static String encode(double lat, double lng, {int precision = 7}) {
    var isEven = true;
    var latMin = -90.0;
    var latMax = 90.0;
    var lngMin = -180.0;
    var lngMax = 180.0;

    var bit = 0;
    var ch = 0;
    var geohash = '';

    while (geohash.length < precision) {
      if (isEven) {
        final mid = (lngMin + lngMax) / 2;
        if (lng >= mid) {
          ch |= 1 << (4 - bit);
          lngMin = mid;
        } else {
          lngMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (lat >= mid) {
          ch |= 1 << (4 - bit);
          latMin = mid;
        } else {
          latMax = mid;
        }
      }

      isEven = !isEven;
      if (bit < 4) {
        bit++;
      } else {
        geohash += _base32[ch];
        bit = 0;
        ch = 0;
      }
    }
    return geohash;
  }

  /// Decodes geohash string to bounding box coordinates `[latMin, latMax, lngMin, lngMax]`.
  static List<double> decodeBounds(String geohash) {
    var isEven = true;
    var latMin = -90.0;
    var latMax = 90.0;
    var lngMin = -180.0;
    var lngMax = 180.0;

    for (var i = 0; i < geohash.length; i++) {
      final c = geohash[i];
      final cd = _base32.indexOf(c);
      for (var j = 4; j >= 0; j--) {
        final mask = 1 << j;
        if (isEven) {
          final mid = (lngMin + lngMax) / 2;
          if ((cd & mask) != 0) {
            lngMin = mid;
          } else {
            lngMax = mid;
          }
        } else {
          final mid = (latMin + latMax) / 2;
          if ((cd & mask) != 0) {
            latMin = mid;
          } else {
            latMax = mid;
          }
        }
        isEven = !isEven;
      }
    }
    return [latMin, latMax, lngMin, lngMax];
  }

  /// Calculates geodesic distance between two points in kilometers using Haversine formula.
  static double distanceKm(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371.0; // Earth radius in km
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);

    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRadians(lat1)) * cos(_toRadians(lat2)) * sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  static double _toRadians(double degree) => degree * pi / 180.0;

  /// Returns the 8 neighboring geohash cells around a center geohash cell.
  /// Solves the cell-boundary edge case where nearby locations sit across a cell border.
  static List<String> getNeighbors(String geohash) {
    final bounds = decodeBounds(geohash);
    final latMin = bounds[0];
    final latMax = bounds[1];
    final lngMin = bounds[2];
    final lngMax = bounds[3];

    final latCenter = (latMin + latMax) / 2;
    final lngCenter = (lngMin + lngMax) / 2;
    final latHeight = latMax - latMin;
    final lngWidth = lngMax - lngMin;

    final p = geohash.length;

    final neighbors = <String>{};
    final offsets = [
      [latHeight, 0.0],
      [-latHeight, 0.0],
      [0.0, lngWidth],
      [0.0, -lngWidth],
      [latHeight, lngWidth],
      [latHeight, -lngWidth],
      [-latHeight, lngWidth],
      [-latHeight, -lngWidth],
    ];

    for (final offset in offsets) {
      final nLat = (latCenter + offset[0]).clamp(-89.9, 89.9);
      var nLng = lngCenter + offset[1];
      if (nLng > 180) nLng -= 360;
      if (nLng < -180) nLng += 360;

      final nHash = encode(nLat, nLng, precision: p);
      if (nHash != geohash) {
        neighbors.add(nHash);
      }
    }

    return neighbors.toList();
  }

  /// Worked example proximity query (Loop 095 Acceptance Criteria):
  /// Given candidate farms, center point, and radius in km:
  /// 1. Finds target geohash prefix and its 8 neighbor cells.
  /// 2. Bounding-box candidate filter via geohash prefix match.
  /// 3. Refines candidates using exact geodesic distance formula.
  static List<Farm> queryProximity({
    required List<Farm> farms,
    required double centerLat,
    required double centerLng,
    required double radiusKm,
    int geohashPrefixLength = 3,
  }) {
    final centerGeohash = encode(centerLat, centerLng, precision: geohashPrefixLength);
    final targetBoxes = {
      centerGeohash,
      ...getNeighbors(centerGeohash).map((g) => g.substring(0, geohashPrefixLength)),
    };

    // Step 1: Broad geohash candidate retrieval
    final candidates = farms.where((farm) {
      if (farm.geohash.length < geohashPrefixLength) return true;
      final farmPrefix = farm.geohash.substring(0, geohashPrefixLength);
      return targetBoxes.contains(farmPrefix);
    });

    // Step 2: Fine-grained geodesic distance filter
    return candidates.where((farm) {
      final dist = distanceKm(centerLat, centerLng, farm.lat, farm.lng);
      return dist <= radiusKm;
    }).toList();
  }
}
