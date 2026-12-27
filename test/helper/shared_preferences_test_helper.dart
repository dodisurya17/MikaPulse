import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

/// A single in-memory store shared by tests in this test file.
///
/// Keep the same instance so the SharedPreferencesAsync singleton
/// continues using a valid platform implementation.
final InMemorySharedPreferencesAsync testPreferences =
    InMemorySharedPreferencesAsync.empty();

/// Registers the in-memory implementation and clears previous test data.
Future<void> setUpTestPreferences() async {
  SharedPreferencesAsyncPlatform.instance = testPreferences;

  await testPreferences.clear(
    const ClearPreferencesParameters(filter: PreferencesFilters()),
    const SharedPreferencesOptions(),
  );
}
