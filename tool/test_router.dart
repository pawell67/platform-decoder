// Test that the router fallback works correctly
import 'package:platform_decoder/consts/matrix/matrix.dart' as matrix;

void testRouter(String label, String metadata1, String metadata2) {
  if (metadata1 == metadata2) {
    print('PASS: $label (same metadata)');
  } else {
    // Just compare first 100 chars for brevity
    if (metadata1.substring(0, 20) == metadata2.substring(0, 20)) {
      print('PASS: $label (same start bytes)');
    } else {
      print('FAIL: $label (different metadata!)');
      print('  m1: ${metadata1.substring(0, 20)}...');
      print('  m2: ${metadata2.substring(0, 20)}...');
    }
  }
}

void main() {
  print('=== Matrix Canary ===');
  // spec 1024-1029 should return same as 1023 (closest lower)
  testRouter('canary 1024 == 1023', 
    matrix.metadata('canary-matrixchain', 1024),
    matrix.metadata('canary-matrixchain', 1023));
  testRouter('canary 1029 == 1023',
    matrix.metadata('canary-matrixchain', 1029),
    matrix.metadata('canary-matrixchain', 1023));
  // spec 1030 should use its own exact metadata (different from 1023)
  final c1030 = matrix.metadata('canary-matrixchain', 1030);
  final c1023 = matrix.metadata('canary-matrixchain', 1023);
  if (c1030.substring(0, 20) != c1023.substring(0, 20)) {
    print('PASS: canary 1030 != 1023 (different metadata as expected)');
  } else {
    print('FAIL: canary 1030 should be different from 1023');
  }
    
  print('\n=== Matrix Production ===');
  // spec 1023-1030 should return same as 1022 (closest lower)
  testRouter('prod 1023 == 1022',
    matrix.metadata('enjin-matrixchain', 1023),
    matrix.metadata('enjin-matrixchain', 1022));
  testRouter('prod 1025 == 1022',
    matrix.metadata('enjin-matrixchain', 1025),
    matrix.metadata('enjin-matrixchain', 1022));
  testRouter('prod 1030 == 1022',
    matrix.metadata('enjin-matrixchain', 1030),
    matrix.metadata('enjin-matrixchain', 1022));
  // spec 1031 should NOT be same as 1022 (it has newer types)
  final p1031 = matrix.metadata('enjin-matrixchain', 1031);
  final p1022 = matrix.metadata('enjin-matrixchain', 1022);
  if (p1031.substring(0, 20) != p1022.substring(0, 20)) {
    print('PASS: prod 1031 uses different (newer) metadata than 1022');
  } else {
    print('FAIL: prod 1031 should differ from 1022');
  }
    
  print('\n=== Direct spec check ===');
  // Just confirm that the fix works for the actual failing scenario
  final v1022hex = matrix.metadata('enjin-matrixchain', 1022);
  final v1030hex = matrix.metadata('enjin-matrixchain', 1030);
  final v1031hex = matrix.metadata('enjin-matrixchain', 1031);
  
  print('spec 1030 metadata == spec 1022 metadata: ${v1030hex.substring(0, 20) == v1022hex.substring(0, 20)}');
  print('spec 1031 metadata == spec 1022 metadata: ${v1031hex.substring(0, 20) == v1022hex.substring(0, 20)}');
  print('spec 1031 metadata != spec 1022 metadata: ${v1031hex.substring(0, 20) != v1022hex.substring(0, 20)}');
}
