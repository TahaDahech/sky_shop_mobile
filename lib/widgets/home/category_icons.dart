import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Category icon widget for navigation
class CategoryIcon extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;

  const CategoryIcon({
    super.key,
    required this.iconPath,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SvgPicture.asset(
                iconPath,
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  Color(0xFF4A9FCC),
                  BlendMode.srcIn,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey[800],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Row of category icons
class CategoryIconsRow extends StatelessWidget {
  final List<CategoryItem> categories;

  const CategoryIconsRow({
    super.key,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: categories
            .map(
              (category) => CategoryIcon(
                iconPath: category.iconPath,
                label: category.label,
                onTap: category.onTap,
              ),
            )
            .toList(),
      ),
    );
  }
}

class CategoryItem {
  final String iconPath;
  final String label;
  final VoidCallback? onTap;

  CategoryItem({
    required this.iconPath,
    required this.label,
    this.onTap,
  });
}

