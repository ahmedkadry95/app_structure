import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../l10n/l10n_extension.dart';
import '../theme/theme_cubit.dart';

/// زرار نهار/ليل — شغّال من أي شاشة.
class ThemeButton extends StatelessWidget {
  final Color? color;

  const ThemeButton({super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeCubit, ThemeMode>(
      builder: (context, mode) {
        final isDark = mode == ThemeMode.dark;
        return IconButton(
          color: color,
          iconSize: 24,
          constraints: const BoxConstraints.tightFor(width: 52, height: 52),
          // بنعرض الوضع اللي هيروحله
          tooltip: isDark ? context.l10n.themeDay : context.l10n.themeNight,
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
          onPressed: () => context.read<ThemeCubit>().toggle(),
        );
      },
    );
  }
}
