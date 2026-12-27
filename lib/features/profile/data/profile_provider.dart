import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import 'profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(appDatabaseProvider));
});

final appProfileProvider = StreamProvider<AppProfileEntry?>((ref) {
  return ref.watch(profileRepositoryProvider).watchProfile();
});
