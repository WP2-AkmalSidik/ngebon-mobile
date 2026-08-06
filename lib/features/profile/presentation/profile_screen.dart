import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:money_note/core/theme/app_colors.dart';
import 'package:money_note/features/auth/presentation/providers/auth_provider.dart';
import 'package:money_note/shared/repositories/profile_repository.dart';
import 'package:money_note/shared/models/user.dart';
import 'package:money_note/shared/providers/profile_provider.dart';
import 'package:money_note/shared/providers/cycle_provider.dart';
import 'package:money_note/features/dashboard/presentation/dashboard_screen.dart';
import 'package:money_note/features/transaction/presentation/transaction_list_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  int? selectedCutoff;
  bool isUpdating = false;

  Future<void> _updateCutoff(int date) async {
    setState(() => isUpdating = true);
    try {
      await ref.read(profileRepositoryProvider).updateCutoff(date);
      setState(() => selectedCutoff = date);
      ref.invalidate(profileProvider);
      ref.invalidate(cyclesProvider);
      ref.invalidate(summaryProvider);
      ref.invalidate(transactionsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tanggal cutoff berhasil diubah ke $date')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengubah tanggal cutoff')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isUpdating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Profil Pengguna',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              
              // Profile Card
              ref.watch(profileProvider).when(
                data: (user) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: const BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              user.name,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'HP: ${user.phone}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                user.role.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Text('Error loading profile: $err'),
              ),
              const SizedBox(height: 16),
              
              // Close Book Button
              ElevatedButton.icon(
                onPressed: () async {
                  try {
                    await ref.read(profileRepositoryProvider).closeCycle();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Buku berhasil ditutup!')),
                      );
                      // Refresh profile data to get the new cycle info if needed
                      ref.invalidate(profileProvider);
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal menutup buku: $e')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.check_circle_outline, color: Colors.black),
                label: const Text('Tutup Buku Hari Ini', style: TextStyle(color: Colors.black)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 24),
              
              // Cutoff Settings
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tentukan tanggal awal bulan (tutup buku)',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Garis akhir (cutoff) bulanan menentukan rentang pemisahan buku pemasukan dan pengeluaran Anda secara berulang.',
                      style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 24),
                    
                    Builder(
                      builder: (context) {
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
                            final userCutoff = ref.watch(profileProvider).valueOrNull?.cutoffDate ?? 25;
                            final effectiveCutoff = selectedCutoff ?? userCutoff;
                            final isSelected = date == effectiveCutoff;
                        return GestureDetector(
                          onTap: isUpdating ? null : () => _updateCutoff(date),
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
                                  date.toString(),
                                  style: TextStyle(
                                    color: isSelected ? Colors.black : AppColors.textSecondary,
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                ),
                            ),
                          ),
                        );
                      },
                    ); // End of GridView.builder
                  },
                ), // End of Builder
              ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Logout Button
              OutlinedButton.icon(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                  context.go('/login');
                },
                icon: const Icon(Icons.exit_to_app, color: AppColors.secondary),
                label: const Text('Keluar dari Akun', style: TextStyle(color: AppColors.secondary)),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: const BorderSide(color: AppColors.secondary),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
