import 'package:flutter/widgets.dart';

import '../../../../core/l10n/l10n_extension.dart';

/// قرش → "1,234.50". الأرقام لاتيني في اللغتين (عادة الكاشير في مصر).
String formatAmount(int piasters) {
  final negative = piasters < 0;
  final abs = piasters.abs();
  final whole = (abs ~/ 100).toString();
  final frac = (abs % 100).toString().padLeft(2, '0');
  final grouped = whole.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return '${negative ? '-' : ''}$grouped.$frac';
}

extension MoneyX on BuildContext {
  /// "125.40 ج.م" — الرقم جوّه علامة LTR عشان ميتقلبش في RTL.
  String money(int piasters) =>
      '\u2066${formatAmount(piasters)}\u2069 ${l10n.posCurrency}';
}
