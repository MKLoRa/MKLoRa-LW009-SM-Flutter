import 'lw009_param_helpers.dart';

class Lw009PayloadConfig {
  const Lw009PayloadConfig({required this.confirmed, required this.retransIndex});

  final bool confirmed;
  final int retransIndex;

  static Lw009PayloadConfig fromBytes(List<int> data) {
    if (data.length < 2) {
      return const Lw009PayloadConfig(confirmed: false, retransIndex: 0);
    }
    return Lw009PayloadConfig(
      confirmed: data[0] == 1,
      retransIndex: (data[1] - 1).clamp(0, 3),
    );
  }

  List<int> toBytes() => [confirmed ? 1 : 0, retransIndex + 1];
}

class Lw009SlaveNotifyEvent {
  const Lw009SlaveNotifyEvent({
    required this.paramKey,
    required this.data,
  });

  final int paramKey;
  final List<int> data;
}

class Lw009DataCodec {
  Lw009DataCodec._();

  static Lw009SlaveNotifyEvent? parseSlaveNotify(List<int> value) {
    if (value.length < 4) {
      return null;
    }
    if (value[0] != 0xED || value[1] != 0x02) {
      return null;
    }
    final paramKey = value[2];
    final length = value[3];
    if (value.length < 4 + length) {
      return null;
    }
    return Lw009SlaveNotifyEvent(
      paramKey: paramKey,
      data: value.sublist(4, 4 + length),
    );
  }

  static int parseParkingDetectionPayloadType(List<int> data) {
    if (data.isEmpty) return 0;
    return Lw009ParamHelpers.uint8(data);
  }

  static int parseBeaconPayloadType(List<int> data) {
    if (data.length < 2) return 0;
    return Lw009ParamHelpers.uint8(data.sublist(1));
  }

  static List<int> encodeParkingDetectionPayloadType(int parking, int beacon) {
    return [parking, beacon];
  }

  static List<String> decodeMacRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(Lw009ParamHelpers.bytesToHex(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeMacRules(List<String> macs) {
    final bytes = <int>[];
    for (final mac in macs) {
      final macBytes = Lw009ParamHelpers.hexToBytes(mac);
      if (macBytes.isEmpty) continue;
      bytes.add(macBytes.length);
      bytes.addAll(macBytes);
    }
    return bytes;
  }

  static List<String> decodeNameRules(List<int> data) {
    final rules = <String>[];
    var index = 0;
    while (index < data.length) {
      final length = data[index];
      index++;
      if (index + length > data.length) break;
      rules.add(String.fromCharCodes(data.sublist(index, index + length)));
      index += length;
    }
    return rules;
  }

  static List<int> encodeNameRules(List<String> names) {
    final bytes = <int>[];
    for (final name in names) {
      final nameBytes = name.codeUnits;
      if (nameBytes.isEmpty) continue;
      bytes.add(nameBytes.length);
      bytes.addAll(nameBytes);
    }
    return bytes;
  }

  static List<int> encodeLoraUplinkStrategy({
    required bool adr,
    required int dr1,
    required int dr2,
  }) =>
      [adr ? 1 : 0, 1, dr1, dr2];
}
