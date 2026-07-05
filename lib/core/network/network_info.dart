import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'network_info.g.dart';

/// Connectivity abstraction so repositories can be tested without the
/// `connectivity_plus` plugin.
abstract interface class NetworkInfo {
  /// Whether the device currently has any network transport.
  Future<bool> get isConnected;

  /// Emits on every connectivity change; used by the offline banner.
  Stream<bool> get onConnectivityChanged;
}

final class ConnectivityNetworkInfo implements NetworkInfo {
  const ConnectivityNetworkInfo(this._connectivity);

  final Connectivity _connectivity;

  @override
  Future<bool> get isConnected async =>
      _hasTransport(await _connectivity.checkConnectivity());

  @override
  Stream<bool> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged.map(_hasTransport);

  // Note: reports transport availability, not verified internet reachability —
  // repositories still treat network calls as fallible.
  static bool _hasTransport(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}

@riverpod
NetworkInfo networkInfo(Ref ref) => ConnectivityNetworkInfo(Connectivity());

/// Seeds with the current status, then follows connectivity changes — so
/// watchers (e.g. the offline banner) have a value immediately instead of
/// waiting for the first transition.
@riverpod
Stream<bool> isOnline(Ref ref) async* {
  final networkInfo = ref.watch(networkInfoProvider);
  yield await networkInfo.isConnected;
  yield* networkInfo.onConnectivityChanged;
}
