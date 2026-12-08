import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';

abstract interface class DashboardPreferencesDataSource {
  Future<bool> areNotificationsRead();
  Future<void> markNotificationsRead();
}

class DashboardPreferencesDataSourceImpl
    implements DashboardPreferencesDataSource {
  const DashboardPreferencesDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  Future<bool> areNotificationsRead() async {
    final value = await _storage.readBool(
      StorageKeys.settingsBox,
      StorageKeys.notificationsReadKey,
    );
    return value ?? false;
  }

  @override
  Future<void> markNotificationsRead() async {
    await _storage.writeBool(
      StorageKeys.settingsBox,
      StorageKeys.notificationsReadKey,
      true,
    );
  }
}
