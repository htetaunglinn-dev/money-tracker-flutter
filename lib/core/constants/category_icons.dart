import 'package:flutter/material.dart';

/// Maps Lucide icon name strings (used in the Next.js app and MongoDB)
/// to Flutter IconData. Always falls back to [Icons.help_outline].
IconData categoryIcon(String? name) {
  return _map[name ?? ''] ?? Icons.help_outline;
}

const Map<String, IconData> _map = {
  // Food & Drink
  'utensils': Icons.restaurant,
  'coffee': Icons.coffee,
  'pizza': Icons.local_pizza,
  'shopping-bag': Icons.shopping_bag,
  'shopping-cart': Icons.shopping_cart,

  // Transport
  'car': Icons.directions_car,
  'bus': Icons.directions_bus,
  'train': Icons.train,
  'plane': Icons.flight,
  'bike': Icons.directions_bike,
  'fuel': Icons.local_gas_station,

  // Home & Utilities
  'home': Icons.home,
  'receipt': Icons.receipt_long,
  'zap': Icons.bolt,
  'wifi': Icons.wifi,
  'phone': Icons.phone,
  'tv': Icons.tv,
  'tool': Icons.build,
  'wrench': Icons.build,

  // Health
  'heart': Icons.favorite,
  'activity': Icons.monitor_heart,
  'pill': Icons.medication,
  'hospital': Icons.local_hospital,
  'stethoscope': Icons.medical_services,

  // Entertainment
  'film': Icons.movie,
  'music': Icons.music_note,
  'gamepad': Icons.sports_esports,
  'book': Icons.menu_book,
  'dumbbell': Icons.fitness_center,

  // Finance
  'dollar-sign': Icons.attach_money,
  'credit-card': Icons.credit_card,
  'trending-up': Icons.trending_up,
  'trending-down': Icons.trending_down,
  'piggy-bank': Icons.savings,
  'wallet': Icons.account_balance_wallet,
  'banknote': Icons.payments,
  'landmark': Icons.account_balance,

  // Income
  'briefcase': Icons.work,
  'gift': Icons.card_giftcard,
  'award': Icons.emoji_events,
  'coins': Icons.monetization_on,

  // Misc
  'tag': Icons.label,
  'more-horizontal': Icons.more_horiz,
  'star': Icons.star,
  'globe': Icons.language,
};
