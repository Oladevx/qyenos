// QYENOS — Buyer Domain: BuyerType Taxonomy
// Loop 102: Buyer business categories and taxonomy extensions.

import 'package:flutter/material.dart';

enum BuyerType {
  supermarket,
  hotelRestaurant,
  processor,
  exporter,
  commodityTrader,
  other,
}

extension BuyerTypeX on BuyerType {
  String get displayName {
    switch (this) {
      case BuyerType.supermarket:
        return 'Supermarket / Retail Chain';
      case BuyerType.hotelRestaurant:
        return 'Hotel / Restaurant / Catering';
      case BuyerType.processor:
        return 'Food Manufacturer / Processor';
      case BuyerType.exporter:
        return 'Agricultural Exporter';
      case BuyerType.commodityTrader:
        return 'Commodity Trader / Aggregator';
      case BuyerType.other:
        return 'Other Business Type';
    }
  }

  String get description {
    switch (this) {
      case BuyerType.supermarket:
        return 'Retail store chain buying fresh produce in bulk for shelves.';
      case BuyerType.hotelRestaurant:
        return 'Hospitality business buying high-quality kitchen ingredients.';
      case BuyerType.processor:
        return 'Factory buying raw crops for agro-processing and packaging.';
      case BuyerType.exporter:
        return 'Trade business purchasing produce for international export.';
      case BuyerType.commodityTrader:
        return 'Wholesaler or broker trading crops in bulk regional markets.';
      case BuyerType.other:
        return 'Specialized produce buyer not listed above.';
    }
  }

  IconData get icon {
    switch (this) {
      case BuyerType.supermarket:
        return Icons.shopping_cart;
      case BuyerType.hotelRestaurant:
        return Icons.restaurant;
      case BuyerType.processor:
        return Icons.factory;
      case BuyerType.exporter:
        return Icons.flight_takeoff;
      case BuyerType.commodityTrader:
        return Icons.storefront;
      case BuyerType.other:
        return Icons.business;
    }
  }
}
