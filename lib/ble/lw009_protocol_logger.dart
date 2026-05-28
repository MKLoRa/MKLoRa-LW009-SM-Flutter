import 'package:flutter/foundation.dart';

import 'lw009_constants.dart';
import 'lw009_param_key.dart';
import 'lw009_protocol_codec.dart';

class Lw009ProtocolLogger {
  Lw009ProtocolLogger._();

  static bool enabled = true;

  static final Map<int, String> _paramNames = {
    for (final key in Lw009ParamKey.values) key.key: key.name,
  };

  static void logTx({
    required String channel,
    required int paramKey,
    required List<int> payload,
  }) {
    if (!_shouldLog) return;

    final param = _paramLabel(paramKey);
    final operation = _operationFromPayload(payload, paramKey);
    final writeData = _writeDataFromPayload(payload);
    debugPrint(
      '[LW009 TX] $channel | $operation $param | frame=${_formatHex(payload)}'
      '${writeData == null ? '' : ' | writeData=${_formatHex(writeData)}'}',
    );
  }

  static void logRx({
    required String channel,
    required List<int> payload,
    bool partialPacket = false,
  }) {
    if (!_shouldLog) return;

    final parsed = Lw009ProtocolCodec.parseReadResponse(payload);
    final paramKey = parsed?.paramKey ?? (payload.length > 2 ? payload[2] : null);
    final param = paramKey == null ? 'unknown' : _paramLabel(paramKey);
    final suffix = partialPacket ? ' (packet chunk)' : '';
    final parsedData = parsed?.data;
    final writeOk =
        paramKey != null && Lw009ProtocolCodec.isWriteSuccess(payload, paramKey);

    debugPrint(
      '[LW009 RX] $channel | $param$suffix | frame=${_formatHex(payload)}'
      '${parsedData == null ? '' : ' | data=${_formatHex(parsedData)}'}'
      '${writeOk ? ' | result=OK' : ''}',
    );
  }

  static void logGattRead({
    required String name,
    required List<int> value,
  }) {
    if (!_shouldLog) return;
    final text = String.fromCharCodes(value.where((b) => b != 0)).trim();
    debugPrint(
      '[LW009 GATT READ] $name | raw=${_formatHex(value)} | text="$text"',
    );
  }

  static void logDisconnectNotify(List<int> value) {
    if (!_shouldLog) return;
    debugPrint('[LW009 NOTIFY] disconnect | raw=${_formatHex(value)}');
  }

  static void logError(String message) {
    if (!_shouldLog) return;
    debugPrint('[LW009 ERROR] $message');
  }

  static bool get _shouldLog => kDebugMode && enabled;

  static String _paramLabel(int paramKey) {
    final name = _paramNames[paramKey];
    return name == null
        ? '0x${paramKey.toRadixString(16).padLeft(2, '0')}'
        : '$name (0x${paramKey.toRadixString(16).padLeft(2, '0')})';
  }

  static String _operationFromPayload(List<int> payload, int paramKey) {
    if (payload.length < 2) {
      return 'UNKNOWN';
    }
    if (paramKey == Lw009ProtocolConstants.passwordCmd) {
      return 'PASSWORD';
    }
    return payload[1] == Lw009ProtocolConstants.flagRead ? 'READ' : 'WRITE';
  }

  static List<int>? _writeDataFromPayload(List<int> payload) {
    if (payload.length < 4) {
      return null;
    }
    if (payload[1] != Lw009ProtocolConstants.flagWrite) {
      return null;
    }
    if (payload[0] == Lw009ProtocolConstants.headPacket) {
      if (payload.length < 6) {
        return null;
      }
      final length = payload[5];
      if (payload.length < 6 + length) {
        return null;
      }
      return payload.sublist(6, 6 + length);
    }
    final length = payload[3];
    if (payload.length < 4 + length) {
      return null;
    }
    final data = payload.sublist(4, 4 + length);
    if (payload[2] == Lw009ProtocolConstants.passwordCmd) {
      return List<int>.filled(data.length, 0x2A);
    }
    return data;
  }

  static String _formatHex(List<int> bytes) {
    if (bytes.isEmpty) {
      return '(empty)';
    }
    return bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(' ');
  }
}
