import 'dart:convert';
import 'dart:typed_data';

import 'lw009_constants.dart';

class Lw009ProtocolCodec {
  Lw009ProtocolCodec._();

  static List<int> buildReadFrame({
    required int paramKey,
    bool packet = false,
  }) {
    if (packet) {
      return [
        Lw009ProtocolConstants.headPacket,
        Lw009ProtocolConstants.flagRead,
        paramKey,
        0x00,
      ];
    }
    return [
      Lw009ProtocolConstants.headSingle,
      Lw009ProtocolConstants.flagRead,
      paramKey,
      0x00,
    ];
  }

  static List<int> buildWriteFrame({
    required int paramKey,
    required List<int> data,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) {
    if (packet) {
      return [
        Lw009ProtocolConstants.headPacket,
        Lw009ProtocolConstants.flagWrite,
        paramKey,
        packetCount,
        packetIndex,
        data.length,
        ...data,
      ];
    }
    return [
      Lw009ProtocolConstants.headSingle,
      Lw009ProtocolConstants.flagWrite,
      paramKey,
      data.length,
      ...data,
    ];
  }

  static List<int> buildPasswordFrame(String password) {
    final passwordBytes = utf8.encode(password);
    return [
      Lw009ProtocolConstants.headSingle,
      Lw009ProtocolConstants.flagWrite,
      Lw009ProtocolConstants.passwordCmd,
      passwordBytes.length,
      ...passwordBytes,
    ];
  }

  static bool isPasswordSuccess(List<int> value) {
    if (value.length < 5) {
      return false;
    }
    return value[0] == Lw009ProtocolConstants.headSingle &&
        value[1] == Lw009ProtocolConstants.flagWrite &&
        value[2] == Lw009ProtocolConstants.passwordCmd &&
        value[3] == 0x01 &&
        value[4] == 0x01;
  }

  static bool isWriteSuccess(List<int> value, int paramKey) {
    if (value.length < 5) {
      return false;
    }
    return value[0] == Lw009ProtocolConstants.headSingle &&
        value[1] == Lw009ProtocolConstants.flagWrite &&
        value[2] == paramKey &&
        value[3] == 0x01 &&
        value[4] == 0x01;
  }

  static Lw009ParsedFrame? parseReadResponse(List<int> value) {
    if (value.isEmpty) {
      return null;
    }
    final header = value[0];
    if (header == Lw009ProtocolConstants.headSingle) {
      if (value.length < 4) {
        return null;
      }
      final paramKey = value[2];
      final length = value[3];
      if (value.length < 4 + length) {
        return null;
      }
      return Lw009ParsedFrame(
        paramKey: paramKey,
        data: value.sublist(4, 4 + length),
      );
    }
    if (header == Lw009ProtocolConstants.headPacket) {
      if (value.length < 6) {
        return null;
      }
      final paramKey = value[2];
      final length = value[5];
      if (value.length < 6 + length) {
        return null;
      }
      return Lw009ParsedFrame(
        paramKey: paramKey,
        data: value.sublist(6, 6 + length),
        packetIndex: value[4],
        packetCount: value[3],
      );
    }
    return null;
  }

  static List<int> reassemblePacketResponses(List<List<int>> packets) {
    if (packets.isEmpty) {
      return const [];
    }
    final first = packets.first;
    if (first.isEmpty || first[0] != Lw009ProtocolConstants.headPacket) {
      return const [];
    }
    final buffer = BytesBuilder();
    for (final packet in packets) {
      if (packet.length < 6) {
        continue;
      }
      final length = packet[5];
      buffer.add(packet.sublist(6, 6 + length));
    }
    final data = buffer.toBytes();
    final paramKey = first[2];
    return [
      Lw009ProtocolConstants.headSingle,
      Lw009ProtocolConstants.flagRead,
      paramKey,
      data.length,
      ...data,
    ];
  }
}

class Lw009ParsedFrame {
  const Lw009ParsedFrame({
    required this.paramKey,
    required this.data,
    this.packetIndex,
    this.packetCount,
  });

  final int paramKey;
  final List<int> data;
  final int? packetIndex;
  final int? packetCount;
}
