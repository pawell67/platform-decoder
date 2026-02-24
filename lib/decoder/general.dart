import 'dart:typed_data';

import 'package:logging/logging.dart';
import 'package:pointycastle/digests/blake2b.dart';
import 'package:polkadart_scale_codec/polkadart_scale_codec.dart';
import 'package:substrate_metadata/substrate_metadata.dart';

import 'chain_info.dart';

final _logger = Logger('Decoder');

/// Compute Blake2b-256 hash of extrinsic bytes and return as hex string.
String computeExtrinsicHash(String raw) {
  final bytes = decodeHex(raw);
  final hash = Blake2bDigest(digestSize: 32).process(Uint8List.fromList(bytes));
  return '0x${encodeHex(hash)}';
}

UncheckedExtrinsic decodeExtrinsic(raw, network, specVersion) {
  final chainInfo = getChainInfo(network, specVersion);
  final codec = UncheckedExtrinsicCodec(chainInfo.registry);
  final input = Input.fromHex(raw);

  // Extrinsics may or may not be length-prefixed (compact encoded length).
  // Try stripping the length prefix first: if the decoded compact value
  // matches the remaining bytes, continue decoding from that position.
  // Otherwise reset and decode from the start without a prefix.
  final lengthValue = CompactCodec.codec.decode(input);
  if (lengthValue == input.remainingLength) {
    // Length-prefixed: decode from after the compact prefix
    try {
      return codec.decode(input);
    } catch (e) {
      _logger.fine('Length-prefixed decode failed, trying without prefix: $e');
    }
  }

  // Not length-prefixed or length-prefixed decode failed: try from start
  input.resetOffset();
  return codec.decode(input);
}

List<EventRecord> decodeEvents(raw, network, specVersion) {
  final input = Input.fromHex(raw);
  final chainInfo = getChainInfo(network, specVersion);

  return chainInfo.eventsCodec.decode(input);
}
