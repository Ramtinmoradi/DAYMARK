import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';

abstract interface class DashboardPreferencesDataSource {
  Future<bool> areNotificationsRead();
  Future<void> markNotificationsRead();
  Future<String?> getAcknowledgedUpcomingSignature();
  Future<void> saveAcknowledgedUpcomingSignature(String signature);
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

  @override
  Future<String?> getAcknowledgedUpcomingSignature() async {
    return _storage.readString(
      StorageKeys.settingsBox,
      StorageKeys.acknowledgedUpcomingSignatureKey,
    );
  }

  @override
  Future<void> saveAcknowledgedUpcomingSignature(String signature) async {
    await _storage.writeString(
      StorageKeys.settingsBox,
      StorageKeys.acknowledgedUpcomingSignatureKey,
      signature,
    );
  }
}
