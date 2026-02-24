import 'package:platform_decoder/consts/matrix/matrix.dart' as matrix;
import 'package:substrate_metadata/substrate_metadata.dart';

void main() {
  final hexMeta = matrix.metadata('enjin-matrixchain', 1031);
  print('Metadata hex length: ${hexMeta.length}');

  final prefixed = RuntimeMetadataPrefixed.fromHex(hexMeta);
  print('Metadata version: ${prefixed.metadata.version}');
  final chainInfo = ChainInfo.fromRuntimeMetadataPrefixed(prefixed);

  // Find ParachainSystem pallet
  final pallet = chainInfo.registry.pallets
      .where((p) => p.name == 'ParachainSystem')
      .firstOrNull;
  if (pallet != null) {
    print('\nParachainSystem pallet at index: ${pallet.index}');
    if (pallet.calls != null) {
      final callsType = pallet.calls!.type;
      print('Calls type ID: $callsType');
      // Get set_validation_data (call index 0)
      final variant = chainInfo.registry.getVariantByIndex(callsType, 0);
      if (variant != null) {
        print('Call: ${variant.name} (index ${variant.index})');
        print('Fields:');
        for (final f in variant.fields) {
          print('  - ${f.name}: type=${f.type} typeName=${f.typeName}');
        }
        // Also dump type 382 (ParachainInherentData)
        _printType(chainInfo, 382, 0, {});
      }
    }
  } else {
    print('ParachainSystem NOT found');
  }
}

void _printType(
  dynamic chainInfo,
  int typeId,
  int depth,
  Set<int> visited,
) {
  if (visited.contains(typeId) || depth > 3) return;
  visited.add(typeId);
  final prefix = '  ' * depth;
  try {
    final pt = chainInfo.registry.typeById(typeId);
    print('${prefix}type $typeId: ${pt.type.path.join("::")}');
    final def = pt.type.typeDef;
    final defType = def.runtimeType.toString();
    if (defType.contains('Composite')) {
      for (final f in (def as dynamic).fields) {
        print('$prefix  field [${f.name ?? ""}]: type=${f.type}');
        _printType(chainInfo, f.type as int, depth + 1, visited);
      }
    } else if (defType.contains('Sequence')) {
      print('$prefix  Sequence<type ${(def as dynamic).type}>');
    } else if (defType.contains('Array')) {
      print('$prefix  [type ${(def as dynamic).type}; ${(def as dynamic).len}]');
    } else if (defType.contains('Primitive')) {
      print('$prefix  Primitive: ${(def as dynamic).primitive}');
    } else if (defType.contains('Compact')) {
      print('$prefix  Compact<type ${(def as dynamic).type}>');
    } else if (defType.contains('Variant')) {
      print('$prefix  Variant (enum)');
    } else {
      print('$prefix  ($defType)');
    }
  } catch (e) {
    print('${prefix}type $typeId: ERROR $e');
  }
}
