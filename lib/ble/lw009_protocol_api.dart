import 'lw009_ble_client.dart';
import 'lw009_param_key.dart';

class Lw009ProtocolApi {
  Lw009ProtocolApi(this._client);

  final Lw009BleClient _client;

  Lw009BleClient get client => _client;

  Future<bool> verifyPassword(String password) {
    return _client.verifyPassword(password);
  }

  Future<Lw009ParamResult> readParam(
    Lw009ParamKey key, {
    bool packet = false,
  }) {
    if (!key.canRead) {
      throw Lw009ProtocolException('Parameter ${key.name} is write-only');
    }
    return _client.readParam(
      paramKey: key.key,
      packet: packet,
    );
  }

  Future<bool> writeParam(
    Lw009ParamKey key,
    List<int> data, {
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) {
    if (!key.canWrite) {
      throw Lw009ProtocolException('Parameter ${key.name} is read-only');
    }
    return _client.writeParam(
      paramKey: key.key,
      data: data,
      packet: packet,
      packetCount: packetCount,
      packetIndex: packetIndex,
    );
  }

  Future<bool> syncTime() => writeParam(
        Lw009ParamKey.timeUtc,
        _utcTimestampBytes(),
      );

  List<int> _utcTimestampBytes() {
    final seconds = DateTime.now().toUtc().millisecondsSinceEpoch ~/ 1000;
    return [
      (seconds >> 24) & 0xFF,
      (seconds >> 16) & 0xFF,
      (seconds >> 8) & 0xFF,
      seconds & 0xFF,
    ];
  }
}

class Lw009DeviceInfoApi {
  Lw009DeviceInfoApi(this._client);

  final Lw009BleClient _client;

  Future<String> readModelNumber() => _client.readModelNumber();
  Future<String> readSerialNumber() => _client.readSerialNumber();
  Future<String> readFirmwareRevision() => _client.readFirmwareRevision();
  Future<String> readHardwareRevision() => _client.readHardwareRevision();
  Future<String> readSoftwareRevision() => _client.readSoftwareRevision();
  Future<String> readManufacturerName() => _client.readManufacturerName();
}
