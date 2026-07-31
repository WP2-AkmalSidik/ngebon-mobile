import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cycle.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:intl/intl.dart';

class CycleDropdown extends ConsumerWidget {
  const CycleDropdown({super.key});

  String _formatCycle(Cycle cycle) {
    if (cycle.status == 'ACTIVE') return 'Bulan Ini';
    return DateFormat('MMMM yyyy', 'id_ID').format(cycle.startDate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cyclesState = ref.watch(cyclesProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);

    return cyclesState.when(
      data: (cycles) {
        if (cycles.isEmpty) return const SizedBox.shrink();

        // If no selected cycle, default to the ACTIVE one or the first one
        final currentCycle = selectedCycle ??
            cycles.firstWhere(
              (c) => c.status == 'ACTIVE',
              orElse: () => cycles.first,
            );

        // Notify the provider if it's null (only on first load)
        if (selectedCycle == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(selectedCycleProvider.notifier).setCycle(currentCycle);
          });
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surface.withValues(alpha: 0.5)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Cycle>(
              value: currentCycle,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.primary, size: 18),
              isDense: true,
              dropdownColor: AppColors.surface,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Colors.white,
              ),
              items: cycles.map((cycle) {
                return DropdownMenuItem<Cycle>(
                  value: cycle,
                  child: Text(_formatCycle(cycle)),
                );
              }).toList(),
              onChanged: (Cycle? newValue) {
                if (newValue != null) {
                  ref.read(selectedCycleProvider.notifier).setCycle(newValue);
                }
              },
            ),
          ),
        );
      },
      loading: () => const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}
