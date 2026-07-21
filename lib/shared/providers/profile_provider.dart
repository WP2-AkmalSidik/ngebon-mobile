import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:money_note/shared/repositories/profile_repository.dart';
import 'package:money_note/shared/models/user.dart';

final profileProvider = FutureProvider.autoDispose<User>((ref) async {
  return ref.read(profileRepositoryProvider).getMe();
});
