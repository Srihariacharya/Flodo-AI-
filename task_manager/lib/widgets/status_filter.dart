import 'package:flutter/material.dart';
import '../utils/constants.dart';

class StatusFilter extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const StatusFilter({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: TaskStatus.allWithFilter.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final status = TaskStatus.allWithFilter[index];
          final isSelected = status == selected;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            child: FilterChip(
              label: Text(
                status,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: 13,
                ),
              ),
              selected: isSelected,
              onSelected: (_) => onChanged(status),
              backgroundColor: AppColors.surface,
              selectedColor: status == 'All'
                  ? AppColors.primary
                  : TaskStatus.getColor(status).withOpacity(0.8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected
                      ? Colors.transparent
                      : AppColors.divider,
                  width: 1,
                ),
              ),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            ),
          );
        },
      ),
    );
  }
}
