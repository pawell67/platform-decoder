import 'canary/canary.dart' as c;
import 'production/production.dart' as p;

String canaryLatest() {
  return c.v1063;
}

String productionLatest() {
  return p.v1063;
}

String metadata(network, specVersion) {
  if (network == 'canary-relaychain') {
    return canarySpec(specVersion);
  }

  return productionSpec(specVersion);
}

/// Returns the spec version whose metadata will actually be used.
/// When the requested version is unknown, the closest lower known version is used.
int resolveSpecVersion(network, int specVersion) {
  if (network == 'canary-relaychain') {
    return _resolveCanarySpec(specVersion);
  }
  return _resolveProductionSpec(specVersion);
}

int _resolveCanarySpec(int v) {
  const known = [
    100, 101, 102, 103, 104, 105, 106, 107, 110, 120,
    1021, 1022, 1023, 1024, 1025, 1026, 1030, 1031, 1032, 1033, 1050, 1060, 1063,
  ];
  return _floorVersion(v, known);
}

int _resolveProductionSpec(int v) {
  const known = [
    100, 101, 102, 110, 120,
    1021, 1022, 1023, 1024, 1025, 1026, 1032, 1050, 1063,
  ];
  return _floorVersion(v, known);
}

int _floorVersion(int v, List<int> known) {
  int best = known.first;
  for (final k in known) {
    if (k <= v) best = k;
  }
  return best;
}

String canarySpec(specVersion) {
  switch (specVersion) {
    case 100:
      return c.v100;
    case 101:
      return c.v101;
    case 102:
      return c.v102;
    case 103:
      return c.v103;
    case 104:
      return c.v104;
    case 105:
      return c.v105;
    case 106:
      return c.v106;
    case 107:
      return c.v107;
    case 110:
      return c.v110;
    case 120:
      return c.v120;
    case 1021:
      return c.v1021;
    case 1022:
      return c.v1022;
    case 1023:
      return c.v1023;
    case 1024:
      return c.v1024;
    case 1025:
      return c.v1025;
    case 1026:
      return c.v1026;
    case 1030:
      return c.v1030;
    case 1031:
      return c.v1031;
    case 1032:
      return c.v1032;
    case 1033:
      return c.v1033;
    case 1050:
      return c.v1050;
    case 1060:
      return c.v1060;
    case 1063:
      return c.v1063;
    default:
      // Use the closest lower known spec version to avoid type definition mismatches
      // when decoding extrinsics from blocks at intermediate (unknown) spec versions.
      if (specVersion < 100) return c.v100;
      if (specVersion < 101) return c.v100;
      if (specVersion < 102) return c.v101;
      if (specVersion < 103) return c.v102;
      if (specVersion < 104) return c.v103;
      if (specVersion < 105) return c.v104;
      if (specVersion < 106) return c.v105;
      if (specVersion < 107) return c.v106;
      if (specVersion < 110) return c.v107;
      if (specVersion < 120) return c.v110;
      if (specVersion < 1021) return c.v120;
      if (specVersion < 1022) return c.v1021;
      if (specVersion < 1023) return c.v1022;
      if (specVersion < 1024) return c.v1023;
      if (specVersion < 1025) return c.v1024;
      if (specVersion < 1026) return c.v1025;
      if (specVersion < 1030) return c.v1026;
      if (specVersion < 1031) return c.v1030;
      if (specVersion < 1032) return c.v1031;
      if (specVersion < 1033) return c.v1032;
      if (specVersion < 1050) return c.v1033;
      if (specVersion < 1060) return c.v1050;
      if (specVersion < 1063) return c.v1060;
      return canaryLatest();
  }
}

String productionSpec(specVersion) {
  switch (specVersion) {
    case 100:
      return p.v100;
    case 101:
      return p.v101;
    case 102:
      return p.v102;
    case 110:
      return p.v110;
    case 120:
      return p.v120;
    case 1021:
      return p.v1021;
    case 1022:
      return p.v1022;
    case 1023:
      return p.v1023;
    case 1024:
      return p.v1024;
    case 1025:
      return p.v1025;
    case 1026:
      return p.v1026;
    case 1032:
      return p.v1032;
    case 1050:
      return p.v1050;
    case 1063:
      return p.v1063;
    default:
      // Use the closest lower known spec version to avoid type definition mismatches
      // when decoding extrinsics from blocks at intermediate (unknown) spec versions.
      if (specVersion < 100) return p.v100;
      if (specVersion < 101) return p.v100;
      if (specVersion < 102) return p.v101;
      if (specVersion < 110) return p.v102;
      if (specVersion < 120) return p.v110;
      if (specVersion < 1021) return p.v120;
      if (specVersion < 1022) return p.v1021;
      if (specVersion < 1023) return p.v1022;
      if (specVersion < 1024) return p.v1023;
      if (specVersion < 1025) return p.v1024;
      if (specVersion < 1026) return p.v1025;
      if (specVersion < 1032) return p.v1026;
      if (specVersion < 1050) return p.v1032;
      if (specVersion < 1063) return p.v1050;
      return productionLatest();
  }
}
