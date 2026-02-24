import 'dart:async';
import 'dart:convert';

import 'package:logging/logging.dart';
import 'package:platform_decoder/decoder/decoder.dart';
import 'package:shelf/shelf.dart';

final logger = Logger('Decoder');

int getLatestSpecVersion(network) {
  if (network == 'enjin-relaychain') {
    return 1063;
  }
  if (network == 'canary-relaychain') {
    return 1063;
  }
  if (network == 'canary' || network == 'canary-matrixchain') {
    return 1031;
  }
  return 1031;
}

Map<String, dynamic> _formatExtrinsic(String raw, network, specVersion) {
  final decoded = decodeExtrinsic(raw, network, specVersion);
  final extrinsic = decoded.toJson();
  extrinsic['extrinsic_hash'] = computeExtrinsicHash(raw);

  // Backward compatibility: map 'call' to 'calls'
  if (extrinsic.containsKey('call')) {
    extrinsic['calls'] = extrinsic['call'];
  }

  return extrinsic;
}

Future<dynamic> handleRequest(Request request) async {
  String content = await utf8.decoder.bind(request.read()).join();
  final Map<String, dynamic> body = jsonDecode(content);
  final network = body['network'] ?? 'enjin-matrixchain';
  final int specVersion = body['spec_version'] ?? getLatestSpecVersion(network);

  if (body['extrinsic'] != null) {
    try {
      return _formatExtrinsic(body['extrinsic'], network, specVersion);
    } catch (e) {
      logger.warning('Failed to decode extrinsic with reason: $e');
      logger.warning('Extrinsic $network v$specVersion: ${body['extrinsic']}');
      return {"error": "Failed to decode extrinsic"};
    }
  }

  if (body['extrinsics'] != null) {
    try {
      final extrinsics = (body['extrinsics'] as List).map((e) {
        return _formatExtrinsic(e, network, specVersion);
      });

      return extrinsics.toList();
    } catch (e) {
      logger.warning('Failed to decode extrinsics with reason: $e');
      logger.warning('Extrinsic $network v$specVersion: ${body['extrinsics']}');
      return {"error": "Failed to decode extrinsics"};
    }
  }

  if (body['events'] != null) {
    try {
      final decoded = decodeEvents(body['events'], network, specVersion);
      final events = decoded.map((e) => e.toJson()).toList();

      return events;
    } catch (e) {
      logger.warning('Failed to decode events with reason: $e');
      logger.warning('Extrinsic $network v$specVersion: ${body['events']}');
      return {"error": "Failed to decode events"};
    }
  }

  return {"error": "Invalid request"};
}
