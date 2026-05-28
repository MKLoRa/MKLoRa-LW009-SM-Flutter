import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/ble_device_info.dart';
import 'lw009_ble_client.dart';
import 'lw009_protocol_api.dart';

class Lw009DeviceSession {
  Lw009DeviceSession._({
    required this.deviceInfo,
    required this.client,
    required this.protocol,
    required this.deviceInfoApi,
  });

  final BleDeviceInfo deviceInfo;
  final Lw009BleClient client;
  final Lw009ProtocolApi protocol;
  final Lw009DeviceInfoApi deviceInfoApi;

  static Lw009DeviceSession? _active;

  static Lw009DeviceSession? get active => _active;

  static Future<Lw009DeviceSession> connect({
    required BleDeviceInfo deviceInfo,
    String? password,
  }) async {
    final bluetoothDevice = BluetoothDevice.fromId(deviceInfo.id.str);
    final client = Lw009BleClient();

    await client.connectWithRetry(bluetoothDevice);

    if (password != null && password.isNotEmpty) {
      final verified = await client.verifyPassword(password);
      if (!verified) {
        await client.disconnect();
        throw Lw009ProtocolException('Password verification failed');
      }
    }

    final session = Lw009DeviceSession._(
      deviceInfo: deviceInfo,
      client: client,
      protocol: Lw009ProtocolApi(client),
      deviceInfoApi: Lw009DeviceInfoApi(client),
    );
    _active = session;
    return session;
  }

  Future<void> disconnect() async {
    await client.disconnect();
    clearActiveIfMatches(this);
  }

  static void clearActiveIfMatches(Lw009DeviceSession session) {
    if (_active == session) {
      _active = null;
    }
  }
}
