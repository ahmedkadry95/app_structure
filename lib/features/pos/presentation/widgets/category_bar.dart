import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/brand_colors.dart';
import '../../domain/entities/category.dart';

/// أيقونات الأقسام. اللي مش موجود هنا بياخد أيقونة عامة.
const _icons = <String, IconData>{
  'coffee': Icons.coffee_outlined,
  'local_drink': Icons.local_drink_outlined,
  'egg': Icons.egg_alt_outlined,
  'lunch_dining': Icons.lunch_dining_outlined,
  'restaurant': Icons.restaurant_outlined,
  'cake': Icons.cake_outlined,
};

IconData categoryIcon(String name) =>
    _icons[name] ?? Icons.restaurant_menu_outlined;

class CategoryBar extends StatelessWidget {
  final List<Category> categories;
  final String selectedId;
  final ValueChanged<String> onSelected;

  const CategoryBar({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return SizedBox(
      height: 64,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppTheme.spacingSm),
        itemBuilder: (context, i) {
          final cat = categories[i];
          return _CategoryChip(
            label: cat.name(lang),
            icon: categoryIcon(cat.icon),
            selected: cat.id == selectedId,
            onTap: () => onSelected(cat.id),
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.brand;
    final fg = selected ? c.onPrimary : c.text;
    return Center(
      child: Material(
        color: selected ? c.primary : c.surface,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? c.primary : c.border),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: fg),
                const SizedBox(width: AppTheme.spacingSm),
                Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: fg,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
