import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

class APICache {
  static final MemCacheStore _store = MemCacheStore(
    maxSize: 10485760,
    maxEntrySize: 1048576,
  );

  static final CacheOptions options = CacheOptions(
    store: _store,
    policy: CachePolicy.forceCache,
    maxStale: const Duration(minutes: 3),
    hitCacheOnNetworkFailure: true,
  );

  static Future<void> clear() async {
    await _store.clean();
  }
}
