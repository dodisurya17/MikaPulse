import 'package:drift/drift.dart';

@DataClassName('MikaMemoryEntry')
class MikaMemories extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Stable key for updating an existing memory.
  // Example: preferred_name, communication_style.
  TextColumn get memoryKey => text().withLength(min: 1, max: 100)();

  // The actual information Mika stores.
  TextColumn get content => text()();

  // Example: profile, preference, project, goal.
  TextColumn get category => text().withLength(min: 1, max: 50)();

  // nonSensitive or sensitive.
  TextColumn get sensitivity => text()
      .withLength(min: 1, max: 20)
      .withDefault(const Constant('nonSensitive'))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {memoryKey},
  ];
}
