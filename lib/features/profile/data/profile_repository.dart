import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class ProfileRepository {
  ProfileRepository(this._database);

  final AppDatabase _database;

  Stream<AppProfileEntry?> watchProfile() {
    return (_database.select(
      _database.appProfiles,
    )..where((profile) => profile.id.equals(1))).watchSingleOrNull();
  }

  Future<void> updateDisplayName(String displayName) async {
    final normalizedName = displayName.trim();

    if (normalizedName.isEmpty) {
      throw ArgumentError('Display name cannot be empty.');
    }

    if (normalizedName.length > 50) {
      throw ArgumentError('Display name cannot exceed 50 characters.');
    }

    await (_database.update(
      _database.appProfiles,
    )..where((profile) => profile.id.equals(1))).write(
      AppProfilesCompanion(
        displayName: Value(normalizedName),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}
