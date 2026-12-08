/// Network connectivity contract. DAYMARK operates 100% offline-first.
abstract interface class NetworkInfo {
  Future<bool> get isConnected;
}

final class LocalOnlyNetworkInfo implements NetworkInfo {
  const LocalOnlyNetworkInfo();

  @override
  Future<bool> get isConnected async => false;
}
