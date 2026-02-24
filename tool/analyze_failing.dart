import 'package:polkadart_scale_codec/polkadart_scale_codec.dart';
import 'package:substrate_metadata/substrate_metadata.dart';
import 'package:platform_decoder/decoder/chain_info.dart';

const String failingHex =
    '0xe1340401008503f22ab9850bcfb69b532c6598699e88cc36485af1dc85e67031b4152ee778957b106c2df4128385444a2725be719b1f608ee9f5f9b6b8fd2af4505a04d5577947069fabdc7f7fad42284bcecf611d44cbb17fdd48392ec4e3dae04870fa37c7855c0c06617572612052826a080000000004525053529048a2426d99c2e57ab9bcafa88db88eee75ee2ea63d213500393e99544076f1b29651570005617572610101221ece78f0202cb6394f67b42a62616035dc69bcbf4b9b63358d584334cdb16c1d5eb2f304aecc6cc2f32b408c0941a3512e861e3cf7970e17aeb3305c908c8f';

void main() {
  final hexStripped =
      failingHex.startsWith('0x') ? failingHex.substring(2) : failingHex;
  final bytes = List<int>.generate(
    hexStripped.length ~/ 2,
    (i) => int.parse(hexStripped.substring(i * 2, i * 2 + 2), radix: 16),
  );

  print('Total bytes: ${bytes.length}');
  print(
    'First 6 bytes: ${bytes.take(6).map((b) => '0x${b.toRadixString(16).padLeft(2, "0")}').join(' ')}',
  );

  // Decode compact prefix manually
  int b0 = bytes[0], b1 = bytes[1];
  int mode = b0 & 0x03;
  print(
    '\nb0=0x${b0.toRadixString(16)}, b1=0x${b1.toRadixString(16)}, mode=$mode',
  );
  if (mode == 1) {
    int compactVal = ((b1 << 8) | b0) >> 2;
    print('Compact (2-byte mode) = $compactVal');
    print('Actual remaining after 2 bytes = ${bytes.length - 2}');
    print('Match: ${compactVal == bytes.length - 2}');
  }

  // Version byte (after 2-byte compact prefix)
  int versionByte = bytes[2];
  print(
    '\nVersion byte (bytes[2]) = 0x${versionByte.toRadixString(16).padLeft(2, "0")} ($versionByte)',
  );
  print('  version (&0x3F) = ${versionByte & 0x3F}');
  final signed = (versionByte & 0x80) != 0;
  final general = (versionByte & 0x40) != 0;
  print('  signed (&0x80) = $signed');
  print('  general (&0x40) = $general');

  // Try decoding with different spec versions
  final networks = ['enjin-matrixchain', 'canary-matrixchain'];
  final specVersions = [1031, 1030, 1029];

  for (final network in networks) {
    for (final specVersion in specVersions) {
      try {
        final chainInfo = getChainInfo(network, specVersion);
        final codec = UncheckedExtrinsicCodec(chainInfo.registry);
        final inp = Input.fromHex(failingHex);
        final compLen = CompactCodec.codec.decode(inp);
        if (compLen == inp.remainingLength) {
          final result = codec.decode(inp);
          print(
            '\nSUCCESS $network v$specVersion: ${result.call.palletName}.${result.call.callName}',
          );
        } else {
          print(
            '\nLENGTH_MISMATCH $network v$specVersion: compact=$compLen remaining=${inp.remainingLength}',
          );
        }
      } catch (e) {
        final msg = e.toString();
        final short = msg.length > 150 ? msg.substring(0, 150) : msg;
        print('\nFAIL $network v$specVersion: $short');
      }
    }
  }
}
