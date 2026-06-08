import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/expense_entity.dart';

class SplitMethodSelector extends StatelessWidget {
  const SplitMethodSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SplitMethod selected;
  final ValueChanged<SplitMethod> onSelected;

  static const _labels = {
    SplitMethod.equal: ('Equal', '÷'),
    SplitMethod.exact: ('Exact', '₹'),
    SplitMethod.percentage: ('Percent', '%'),
    SplitMethod.shares: ('Shares', '#'),
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: SplitMethod.values.map((m) {
          final (label, icon) = _labels[m]!;
          final isSelected = selected == m;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onSelected(m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryContainer : AppColors.surfaceVariant,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      icon,
                      style: TextStyle(
                        color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
