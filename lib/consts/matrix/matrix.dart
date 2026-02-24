import 'canary/canary.dart' as c;
import 'production/production.dart' as p;

String canaryLatest() {
  return c.v1031;
}

String productionLatest() {
  return p.v1031;
}

String metadata(network, specVersion) {
  if (network == 'canary-matrixchain' || network == 'canary') {
    return canarySpec(specVersion);
  }

  return productionSpec(specVersion);
}

/// Returns the spec version whose metadata will actually be used.
/// When the requested version is unknown, the closest lower known version is used.
int resolveSpecVersion(network, int specVersion) {
  if (network == 'canary-matrixchain' || network == 'canary') {
    return _resolveCanarySpec(specVersion);
  }
  return _resolveProductionSpec(specVersion);
}

int _resolveCanarySpec(int v) {
  const known = [
    500, 600, 601, 602, 604, 605, 1000, 1001, 1002, 1003, 1004, 1005, 1006,
    1010, 1011, 1012, 1013, 1020, 1021, 1022, 1023, 1030, 1031,
  ];
  return _floorVersion(v, known);
}

int _resolveProductionSpec(int v) {
  const known = [
    603, 604, 605, 1000, 1002, 1003, 1004, 1005, 1006, 1012, 1014, 1022, 1031,
  ];
  return _floorVersion(v, known);
}

int _floorVersion(int v, List<int> known) {
  // Return exact match or the largest known version <= v
  int best = known.first;
  for (final k in known) {
    if (k <= v) best = k;
  }
  return best;
}

String canarySpec(specVersion) {
  switch (specVersion) {
    case 500:
      return c.v500;
    case 600:
      return c.v600;
    case 601:
      return c.v601;
    case 602:
      return c.v602;
    case 604:
      return c.v604;
    case 605:
      return c.v605;
    case 1000:
      return c.v1000;
    case 1001:
      return c.v1001;
    case 1002:
      return c.v1002;
    case 1003:
      return c.v1003;
    case 1004:
      return c.v1004;
    case 1005:
      return c.v1005;
    case 1006:
      return c.v1006;
    case 1010:
      return c.v1010;
    case 1011:
      return c.v1011;
    case 1012:
      return c.v1012;
    case 1013:
      return c.v1013;
    case 1020:
      return c.v1020;
    case 1021:
      return c.v1021;
    case 1022:
      return c.v1022;
    case 1023:
      return c.v1023;
    case 1030:
      return c.v1030;
    case 1031:
      return c.v1031;
    default:
      // Use the closest lower known spec version to avoid type definition mismatches
      // when decoding extrinsics from blocks at intermediate (unknown) spec versions.
      if (specVersion < 500) return c.v500;
      if (specVersion < 604) return c.v500;
      if (specVersion < 605) return c.v604;
      if (specVersion < 1000) return c.v605;
      if (specVersion < 1002) return c.v1000;
      if (specVersion < 1003) return c.v1001;
      if (specVersion < 1004) return c.v1002;
      if (specVersion < 1005) return c.v1003;
      if (specVersion < 1006) return c.v1004;
      if (specVersion < 1010) return c.v1005;
      if (specVersion < 1011) return c.v1010;
      if (specVersion < 1012) return c.v1011;
      if (specVersion < 1013) return c.v1012;
      if (specVersion < 1020) return c.v1013;
      if (specVersion < 1021) return c.v1020;
      if (specVersion < 1022) return c.v1021;
      if (specVersion < 1023) return c.v1022;
      if (specVersion < 1030) return c.v1023;
      if (specVersion < 1031) return c.v1030;
      return canaryLatest();
  }
}

String productionSpec(specVersion) {
  switch (specVersion) {
    case 603:
      return p.v603;
    case 604:
      return p.v604;
    case 605:
      return p.v605;
    case 1000:
      return p.v1000;
    case 1002:
      return p.v1002;
    case 1003:
      return p.v1003;
    case 1004:
      return p.v1004;
    case 1005:
      return p.v1005;
    case 1006:
      return p.v1006;
    case 1012:
      return p.v1012;
    case 1014:
      return p.v1014;
    case 1022:
      return p.v1022;
    case 1031:
      return p.v1031;
    default:
      // Use the closest lower known spec version to avoid type definition mismatches
      // when decoding extrinsics from blocks at intermediate (unknown) spec versions.
      if (specVersion < 603) return p.v603;
      if (specVersion < 604) return p.v603;
      if (specVersion < 605) return p.v604;
      if (specVersion < 1000) return p.v605;
      if (specVersion < 1002) return p.v1000;
      if (specVersion < 1003) return p.v1002;
      if (specVersion < 1004) return p.v1003;
      if (specVersion < 1005) return p.v1004;
      if (specVersion < 1006) return p.v1005;
      if (specVersion < 1012) return p.v1006;
      if (specVersion < 1014) return p.v1012;
      if (specVersion < 1022) return p.v1014;
      if (specVersion < 1031) return p.v1022;
      return productionLatest();
  }
}
