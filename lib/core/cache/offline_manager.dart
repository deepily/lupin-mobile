import 'dart:async';
import '../../services/network/network_connectivity_service.dart';
import '../storage/storage_manager.dart';
import 'cache_manager.dart';
import 'cache_policy.dart';

/// Offline support manager
class OfflineManager {
  static OfflineManager? _instance;
  final StorageManager _storage;
  final Map<String, CacheManager> _cacheManagers = {};
  
  late final StreamSubscription<NetworkState> _networkSubscription;
  final StreamController<OfflineEvent> _eventController = StreamController<OfflineEvent>.broadcast();
  
  bool _isOnline = true;

  OfflineManager._(this._storage) {
    _followNetwork();
  }

  /// Get singleton instance
  static Future<OfflineManager> getInstance() async {
    if (_instance == null) {
      final storage = await StorageManager.getInstance();
      _instance = OfflineManager._(storage);
    }
    return _instance!;
  }

  /// Follows [NetworkConnectivityService], the app's one source of connectivity.
  ///
  /// The current state is read first, because the stream does not replay it.
  void _followNetwork() {
    final network = NetworkConnectivityService();
    _isOnline            = _hasInterface( network.currentState );
    _networkSubscription = network.networkStateStream.listen( _onNetworkState );
  }

  /// Check if device is online
  bool get isOnline => _isOnline;

  /// Check if device is offline
  bool get isOffline => !_isOnline;

  /// Get cache manager for a specific type
  CacheManager<T> getCacheManager<T>({
    required String cacheKey,
    required Map<String, dynamic> Function(T) toJson,
    required T Function(Map<String, dynamic>) fromJson,
    CachePolicy policy = CachePolicy.defaultPolicy,
    int Function(T)? calculateSize,
  }) {
    final key = '${cacheKey}_${T.toString()}';
    
    if (!_cacheManagers.containsKey(key)) {
      _cacheManagers[key] = CacheManager<T>(
        cacheKey: cacheKey,
        toJson: toJson,
        fromJson: fromJson,
        policy: policy,
        calculateSize: calculateSize,
        storage: _storage,
      );
    }
    
    return _cacheManagers[key] as CacheManager<T>;
  }

  /// Cache data for offline use
  Future<void> cacheForOffline<T>(
    String cacheKey,
    String itemKey,
    T data, {
    Map<String, dynamic>? metadata,
    CachePolicy? policy,
    required Map<String, dynamic> Function(T) toJson,
    required T Function(Map<String, dynamic>) fromJson,
  }) async {
    final cacheManager = getCacheManager<T>(
      cacheKey: cacheKey,
      toJson: toJson,
      fromJson: fromJson,
      policy: policy ?? CachePolicy.offlineFirst,
    );
    
    await cacheManager.put(itemKey, data, metadata: metadata);
    _eventController.add(OfflineCacheEvent(cacheKey, itemKey));
  }

  /// Get cached data (offline-first)
  Future<T?> getCachedData<T>(
    String cacheKey,
    String itemKey, {
    required Map<String, dynamic> Function(T) toJson,
    required T Function(Map<String, dynamic>) fromJson,
    CachePolicy? policy,
  }) async {
    final cacheManager = getCacheManager<T>(
      cacheKey: cacheKey,
      toJson: toJson,
      fromJson: fromJson,
      policy: policy ?? CachePolicy.offlineFirst,
    );
    
    return await cacheManager.get(itemKey);
  }

  /// Get offline statistics
  Future<OfflineStats> getOfflineStats() async {
    int totalCachedItems = 0;
    int totalCacheSize = 0;
    final cacheManagerStats = <String, CacheStats>{};
    
    for (final entry in _cacheManagers.entries) {
      final stats = entry.value.getStats();
      cacheManagerStats[entry.key] = stats;
      totalCachedItems += stats.itemCount;
      totalCacheSize += stats.totalSizeBytes;
    }
    
    return OfflineStats(
      isOnline: _isOnline,
      totalCachedItems: totalCachedItems,
      totalCacheSize: totalCacheSize,
      cacheManagerStats: cacheManagerStats,
    );
  }

  /// Clear all offline data
  Future<void> clearOfflineData() async {
    // Clear all cache managers
    for (final cacheManager in _cacheManagers.values) {
      await cacheManager.clear();
    }
    
    _eventController.add(OfflineClearEvent());
  }

  /// Stream of offline events
  Stream<OfflineEvent> get events => _eventController.stream;

  /// Dispose resources
  void dispose() {
    _networkSubscription.cancel();
    _eventController.close();
    
    for (final cacheManager in _cacheManagers.values) {
      cacheManager.dispose();
    }
    _cacheManagers.clear();
  }

  // Private methods

  /// True unless the device has no network interface at all.
  ///
  /// A server that does not answer leaves the device online, so a request still tries it and can fall back to cache.
  bool _hasInterface( NetworkState state ) => state != NetworkState.disconnected;

  void _onNetworkState( NetworkState state ) {
    final online = _hasInterface( state );
    if ( online == _isOnline ) return;
    _isOnline = online;
    _eventController.add( OfflineStatusEvent( online ) );
  }
}

/// Offline statistics
class OfflineStats {
  /// Whether the device is online.
  final bool isOnline;
  /// Items cached across all managers.
  final int totalCachedItems;
  /// Total size of all caches.
  final int totalCacheSize;
  /// Statistics per cache manager.
  final Map<String, CacheStats> cacheManagerStats;

  /// Creates a [OfflineStats].
  const OfflineStats({
    required this.isOnline,
    required this.totalCachedItems,
    required this.totalCacheSize,
    required this.cacheManagerStats,
  });

  /// Serializes to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'is_online': isOnline,
      'total_cached_items': totalCachedItems,
      'total_cache_size': totalCacheSize,
      'cache_manager_stats': cacheManagerStats.map(
        (key, value) => MapEntry(key, value.toJson()),
      ),
    };
  }
}

/// Base offline event
abstract class OfflineEvent {
  /// When the event was created.
  final DateTime timestamp = DateTime.now();
}

/// Offline status change event
class OfflineStatusEvent extends OfflineEvent {
  /// Whether the device is online.
  final bool isOnline;
  /// Creates the event.
  OfflineStatusEvent(this.isOnline);
}

/// Offline cache event
class OfflineCacheEvent extends OfflineEvent {
  /// Key of the cache this manager serves.
  final String cacheKey;
  /// Key of the item.
  final String itemKey;
  /// Creates the event.
  OfflineCacheEvent(this.cacheKey, this.itemKey);
}

/// Offline clear event
class OfflineClearEvent extends OfflineEvent {}