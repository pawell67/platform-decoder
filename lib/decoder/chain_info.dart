import 'package:dotenv/dotenv.dart';
import 'package:logging/logging.dart';
import 'package:platform_decoder/consts/enjin/enjin.dart' as enjin;
import 'package:platform_decoder/consts/matrix/matrix.dart' as matrix;
import 'package:substrate_metadata/substrate_metadata.dart';

final logger = Logger('Decoder');

var env = DotEnv(includePlatformEnvironment: true)..load();
int specPerIsolate =
    int.tryParse(env.getOrElse('SPEC_PER_ISOLATE', () => '4')) ?? 4;
int specExpireDuration =
    int.tryParse(env.getOrElse('SPEC_EXPIRE_DURATION', () => '300')) ?? 300;

/// Simple LRU cache for ChainInfo instances keyed by spec name.
final Map<String, _CacheEntry> _cache = {};
final List<String> _accessOrder = [];

class _CacheEntry {
  final ChainInfo chainInfo;
  final DateTime addedAt;

  _CacheEntry(this.chainInfo) : addedAt = DateTime.now();

  bool get isExpired =>
      DateTime.now().difference(addedAt).inSeconds > specExpireDuration;
}

void _evictExpired() {
  final expired = _cache.entries.where((e) => e.value.isExpired).map((e) => e.key).toList();
  for (final key in expired) {
    _cache.remove(key);
    _accessOrder.remove(key);
  }
}

void _touchKey(String key) {
  _accessOrder.remove(key);
  _accessOrder.insert(0, key);

  // Evict LRU entries beyond capacity
  while (_cache.length > specPerIsolate && _accessOrder.isNotEmpty) {
    final lruKey = _accessOrder.removeLast();
    _cache.remove(lruKey);
  }
}

String getSpecName(String network, int specVersion) {
  if (network == 'canary-matrixchain') {
    return 'matrix-$specVersion';
  }
  if (network == 'enjin-matrixchain') {
    return 'matrix-enjin-$specVersion';
  }
  if (network == 'canary-relaychain') {
    return 'canary-$specVersion';
  }

  return 'enjin-$specVersion';
}

String _getMetadataHex(String network, int specVersion) {
  if (network == 'canary-relaychain' || network == 'enjin-relaychain') {
    return enjin.metadata(network, specVersion);
  }

  return matrix.metadata(network, specVersion);
}

/// Resolves the spec version to the closest available known version.
/// This prevents type-mismatch errors when blocks from older spec versions
/// are decoded using metadata from a newer spec version.
int _resolveSpecVersion(String network, int specVersion) {
  if (network == 'canary-relaychain' || network == 'enjin-relaychain') {
    return enjin.resolveSpecVersion(network, specVersion);
  }
  return matrix.resolveSpecVersion(network, specVersion);
}

ChainInfo getChainInfo(network, specVersion) {
  _evictExpired();

  final network_ = network as String;
  final specVersion_ = specVersion as int;
  final resolvedSpec = _resolveSpecVersion(network_, specVersion_);

  if (resolvedSpec != specVersion_) {
    logger.warning(
      'Spec v$specVersion_ not found for $network_; '
      'using closest available v$resolvedSpec to avoid type-mismatch errors.',
    );
  }

  final specName = getSpecName(network_, resolvedSpec);
  final cached = _cache[specName];

  if (cached != null && !cached.isExpired) {
    _touchKey(specName);
    return cached.chainInfo;
  }

  logger.info("Metadata $network_ v$resolvedSpec instantiated");

  final metadataHex = _getMetadataHex(network_, resolvedSpec);
  final prefixed = RuntimeMetadataPrefixed.fromHex(metadataHex);
  final chainInfo = ChainInfo.fromRuntimeMetadataPrefixed(prefixed);

  _cache[specName] = _CacheEntry(chainInfo);
  _touchKey(specName);

  return chainInfo;
}
