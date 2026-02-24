import 'package:platform_decoder/consts/matrix/matrix.dart' as matrix;
import 'package:substrate_metadata/substrate_metadata.dart';

List<String> getParachainFields(String network, int specVersion) {
  try {
    final hexMeta = matrix.metadata(network, specVersion);
    final prefixed = RuntimeMetadataPrefixed.fromHex(hexMeta);
    final chainInfo = ChainInfo.fromRuntimeMetadataPrefixed(prefixed);

    final pallet = chainInfo.registry.pallets
        .where((p) => p.name == 'ParachainSystem')
        .firstOrNull;
    if (pallet == null) return ['pallet not found'];
    if (pallet.calls == null) return ['no calls'];

    final variant = chainInfo.registry.getVariantByIndex(pallet.calls!.type, 0);
    if (variant == null) return ['call not found'];

    final dataField = variant.fields.first;
    final dataTypeId = dataField.type;
    final pt = chainInfo.registry.typeById(dataTypeId);
    final def = pt.type.typeDef;
    if (def.runtimeType.toString().contains('Composite')) {
      return (def as dynamic).fields.map<String>((f) => '${f.name}: type=${f.type}').toList();
    }
    return ['not composite'];
  } catch (e) {
    return ['ERROR: $e'];
  }
}

void main() {
  final specs = [1022, 1031];
  final networks = ['enjin-matrixchain', 'canary-matrixchain'];

  for (final network in networks) {
    print('\n=== $network ===');
    for (final spec in specs) {
      print('\n  Spec $spec ParachainInherentData fields:');
      final fields = getParachainFields(network, spec);
      for (final f in fields) {
        print('    - $f');
      }
    }
  }
}
