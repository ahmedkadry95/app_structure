import 'package:flutter/material.dart';

import '../../domain/entities/order.dart';

/// أيقونات الأقسام (الاسم جاي من السيرفر). اللي مش موجود بياخد أيقونة عامة.
const _categoryIcons = <String, IconData>{
  'coffee': Icons.coffee_outlined,
  'local_drink': Icons.local_drink_outlined,
  'egg': Icons.egg_alt_outlined,
  'lunch_dining': Icons.lunch_dining_outlined,
  'restaurant': Icons.restaurant_outlined,
  'cake': Icons.cake_outlined,
  'snacks': Icons.cookie_outlined,
  'beans': Icons.shopping_bag_outlined,
};

IconData categoryIcon(String name) =>
    _categoryIcons[name] ?? Icons.restaurant_menu_outlined;

const _tenderIcons = <String, IconData>{
  'cash': Icons.payments_outlined,
  'card': Icons.credit_card_outlined,
  'meeza': Icons.contactless_outlined,
  'instapay': Icons.qr_code_2_outlined,
  'wallet': Icons.phone_iphone_outlined,
};

IconData tenderIcon(String name) =>
    _tenderIcons[name] ?? Icons.account_balance_wallet_outlined;

IconData orderTypeIcon(OrderType type) => switch (type) {
  OrderType.takeaway => Icons.shopping_bag_outlined,
  OrderType.dineIn => Icons.table_restaurant_outlined,
  OrderType.delivery => Icons.delivery_dining_outlined,
};
