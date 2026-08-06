import 'package:flutter/material.dart';
import 'package:money_note/core/theme/app_colors.dart';

class CutoffGridSelector extends StatelessWidget {
  final int activeCutoff;
  final bool isUpdating;
  final ValueChanged<int> onSelectCutoff;

  const CutoffGridSelector({
    super.key,
    required this.activeCutoff,
    required this.isUpdating,
    required this.onSelectCutoff,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: daysInMonth,
      itemBuilder: (context, index) {
        final date = index + 1;
        final isSelected = date == activeCutoff;

        return GestureDetector(
          onTap: isUpdating ? null : () => onSelectCutoff(date),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: isUpdating && isSelected
                  ? const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(color: Colors.black, strokeWidth: 2),
                    )
                  : Text(
                      '$date',
                      style: TextStyle(
                        color: isSelected ? Colors.black : Colors.white,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }
}
