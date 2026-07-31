import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/shared/models/cycle.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:intl/intl.dart';

class CycleDropdown extends ConsumerWidget {
  final bool isExpanded;
  
  const CycleDropdown({super.key, this.isExpanded = false});

  String _formatCycle(Cycle cycle) {
    if (cycle.status == 'ACTIVE') return 'Bulan Ini (Aktif)';
    return DateFormat('MMMM yyyy', 'id_ID').format(cycle.startDate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cyclesState = ref.watch(cyclesProvider);
    final selectedCycle = ref.watch(selectedCycleProvider);

    return cyclesState.when(
      data: (cycles) {
        if (cycles.isEmpty) return const SizedBox.shrink();

        final currentCycle = selectedCycle ??
            cycles.firstWhere(
              (c) => c.status == 'ACTIVE',
              orElse: () => cycles.first,
            );

        if (selectedCycle == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ref.read(selectedCycleProvider.notifier).setCycle(currentCycle);
          });
        }

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface, // bg-neutral-900
            borderRadius: BorderRadius.circular(12), // rounded-xl
            border: Border.all(color: AppColors.surface.withValues(alpha: 0.5)), // border-neutral-800
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Cycle>(
              value: currentCycle,
              icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textSecondary, size: 20),
              isDense: true,
              isExpanded: isExpanded,
              dropdownColor: AppColors.surface,
              style: const TextStyle(
                fontSize: 14, // text-sm
                fontWeight: FontWeight.w500, // font-medium
                color: Colors.white, // text-white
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
