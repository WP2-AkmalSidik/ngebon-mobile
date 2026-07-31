import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:money_note/shared/models/cycle.dart';
import 'package:money_note/shared/repositories/cycle_repository.dart';

part 'cycle_provider.g.dart';

@riverpod
Future<List<Cycle>> cycles(CyclesRef ref) async {
  return ref.read(cycleRepositoryProvider).getCycles();
}

@Riverpod(keepAlive: true)
class SelectedCycle extends _$SelectedCycle {
  @override
  Cycle? build() {
    return null;
  }

  void setCycle(Cycle? cycle) {
    state = cycle;
  }
}
