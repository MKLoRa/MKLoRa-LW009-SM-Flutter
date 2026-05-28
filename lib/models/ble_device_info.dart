import 'package:flutter_blue_plus/flutter_blue_plus.dart';

String hexString(List<int> data) {
  return data
      .map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase())
      .join(' ');
}

class BleDeviceInfo {
  final DeviceIdentifier id;
  final String name;
  final String macAddress;
  final int rssi;
  final int? txPowerLevel;
  final int deviceType;
  final int lowPowerState;
  final int batteryVoltageMv;
  final bool passwordEnabled;
  final bool parkingOccupied;
  final int parkingDetectionMode;
  final int selfTestStatus;
  final bool parkingCalibrated;
  final List<int> rawServiceData;
  final int lastScanMs;
  final int scanIntervalMs;

  BleDeviceInfo({
    required this.id,
    required this.name,
    required this.macAddress,
    required this.rssi,
    required this.txPowerLevel,
    required this.deviceType,
    required this.lowPowerState,
    required this.batteryVoltageMv,
    required this.passwordEnabled,
    this.parkingOccupied = false,
    this.parkingDetectionMode = 0,
    this.selfTestStatus = 0,
    this.parkingCalibrated = false,
    required this.rawServiceData,
    this.lastScanMs = 0,
    this.scanIntervalMs = 0,
  });

  String get scanIntervalLabel =>
      scanIntervalMs == 0 ? '<->N/A' : '<->${scanIntervalMs}ms';

  /// MAC from advertisement service data (deviceType + 6 bytes). Used on iOS
  /// where [DeviceIdentifier] is a UUID, not the chip MAC.
  String get advertisementMac =>
      macFromAdvertisementData(rawServiceData) ?? macAddress;

  BleDeviceInfo copyWith({
    DeviceIdentifier? id,
    String? name,
    String? macAddress,
    int? rssi,
    int? txPowerLevel,
    int? deviceType,
    int? lowPowerState,
    int? batteryVoltageMv,
    bool? passwordEnabled,
    bool? parkingOccupied,
    int? parkingDetectionMode,
    int? selfTestStatus,
    bool? parkingCalibrated,
    List<int>? rawServiceData,
    int? lastScanMs,
    int? scanIntervalMs,
  }) {
    return BleDeviceInfo(
      id: id ?? this.id,
      name: name ?? this.name,
      macAddress: macAddress ?? this.macAddress,
      rssi: rssi ?? this.rssi,
      txPowerLevel: txPowerLevel ?? this.txPowerLevel,
      deviceType: deviceType ?? this.deviceType,
      lowPowerState: lowPowerState ?? this.lowPowerState,
      batteryVoltageMv: batteryVoltageMv ?? this.batteryVoltageMv,
      passwordEnabled: passwordEnabled ?? this.passwordEnabled,
      parkingOccupied: parkingOccupied ?? this.parkingOccupied,
      parkingDetectionMode: parkingDetectionMode ?? this.parkingDetectionMode,
      selfTestStatus: selfTestStatus ?? this.selfTestStatus,
      parkingCalibrated: parkingCalibrated ?? this.parkingCalibrated,
      rawServiceData: rawServiceData ?? this.rawServiceData,
      lastScanMs: lastScanMs ?? this.lastScanMs,
      scanIntervalMs: scanIntervalMs ?? this.scanIntervalMs,
    );
  }

  static String _macFromBytes(List<int> macBytes) {
    return macBytes
        .map((b) => (b & 0xFF).toRadixString(16).padLeft(2, '0').toUpperCase())
        .join(':');
  }

  /// Parses chip MAC from AA13 service data: 1-byte deviceType + 6-byte MAC.
  static String? macFromAdvertisementData(List<int> data) {
    if (data.isEmpty) {
      return null;
    }

    var offset = 0;
    // Some platforms include the 16-bit service UUID prefix in the payload.
    if (data.length >= 9 && data[0] == 0xAA && data[1] == 0x13) {
      offset = 2;
    }
    if (data.length < offset + 7) {
      return null;
    }

    return _macFromBytes(data.sublist(offset + 1, offset + 7));
  }

  static int _deviceTypeFromAdvertisementData(List<int> data) {
    var offset = 0;
    if (data.length >= 9 && data[0] == 0xAA && data[1] == 0x13) {
      offset = 2;
    }
    return data[offset] & 0xFF;
  }

  static List<int>? _advPayloadFromScanResult(ScanResult result) {
    const advServiceUuid = '0000aa13-0000-1000-8000-00805f9b34fb';
    final byUuid = result.advertisementData.serviceData[Guid(advServiceUuid)];
    if (byUuid != null && (byUuid.length == 23 || byUuid.length == 24)) {
      return byUuid;
    }

    // iOS may expose service data under a different map key; match by length.
    for (final data in result.advertisementData.serviceData.values) {
      if (data.length == 23 || data.length == 24) {
        return data;
      }
    }
    return null;
  }

  static BleDeviceInfo? fromScanResult(ScanResult result) {
    final data = _advPayloadFromScanResult(result);
    if (data == null) {
      return null;
    }

    var offset = 0;
    if (data.length >= 9 && data[0] == 0xAA && data[1] == 0x13) {
      offset = 2;
    }
    if (data.length < offset + 10) {
      return null;
    }

    final deviceType = _deviceTypeFromAdvertisementData(data);
    final macAddress = macFromAdvertisementData(data);
    if (macAddress == null) {
      return null;
    }
    final batteryVoltageMv =
        ((data[offset + 7] & 0xFF) << 8) | (data[offset + 8] & 0xFF);
    final status = data[offset + 9] & 0xFF;
    final lowPowerState = (status >> 7) & 0x01;
    final passwordEnabled = ((status >> 6) & 0x01) == 1;
    final parkingOccupied = ((status >> 5) & 0x01) == 1;
    final parkingDetectionMode = (status >> 3) & 0x03;
    final selfTestStatus = (status >> 1) & 0x03;
    final parkingCalibrated = (status & 0x01) == 1;

    return BleDeviceInfo(
      id: result.device.remoteId,
      name: result.advertisementData.advName.isNotEmpty
          ? result.advertisementData.advName
          : result.device.advName,
      macAddress: macAddress,
      rssi: result.rssi,
      txPowerLevel: result.advertisementData.txPowerLevel,
      deviceType: deviceType,
      lowPowerState: lowPowerState,
      batteryVoltageMv: batteryVoltageMv,
      passwordEnabled: passwordEnabled,
      parkingOccupied: parkingOccupied,
      parkingDetectionMode: parkingDetectionMode,
      selfTestStatus: selfTestStatus,
      parkingCalibrated: parkingCalibrated,
      rawServiceData: data,
    );
  }
}
