import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import 'lw009_constants.dart';
import 'lw009_data_codec.dart';
import 'lw009_disconnect_event.dart';
import 'lw009_protocol_codec.dart';
import 'lw009_protocol_logger.dart';

class Lw009BleClient {
  BluetoothDevice? _device;
  BluetoothCharacteristic? _passwordChar;
  BluetoothCharacteristic? _disconnectChar;
  BluetoothCharacteristic? _paramsChar;
  BluetoothCharacteristic? _slaveNotifyChar;
  BluetoothCharacteristic? _modelNumberChar;
  BluetoothCharacteristic? _serialNumberChar;
  BluetoothCharacteristic? _firmwareRevisionChar;
  BluetoothCharacteristic? _hardwareRevisionChar;
  BluetoothCharacteristic? _softwareRevisionChar;
  BluetoothCharacteristic? _manufacturerNameChar;

  final Map<String, StreamSubscription<List<int>>> _notifySubscriptions = {};
  final Map<String, Completer<List<int>>> _pendingRequests = {};
  final Map<String, List<List<int>>> _packetBuffers = {};
  final _disconnectController = StreamController<Lw009DisconnectEvent>.broadcast();
  int? _pendingDisconnectType;
  final _slaveNotifyController =
      StreamController<Lw009SlaveNotifyEvent>.broadcast();
  StreamSubscription<BluetoothConnectionState>? _connectionStateSubscription;
  Future<void> _requestChain = Future<void>.value();

  Stream<Lw009DisconnectEvent> get disconnectEvents => _disconnectController.stream;

  Stream<Lw009SlaveNotifyEvent> get slaveNotifyEvents => _slaveNotifyController.stream;

  BluetoothDevice? get device => _device;
  bool get isConnected => _device?.isConnected ?? false;

  Future<void> connectWithRetry(BluetoothDevice device) async {
    _device = device;
    final deadline = DateTime.now().add(Lw009ProtocolConstants.connectTotalTimeout);
    Object? lastError;

    for (var attempt = 0; attempt < Lw009ProtocolConstants.connectMaxAttempts; attempt++) {
      final remaining = deadline.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        throw TimeoutException(
          'Connection timed out after ${Lw009ProtocolConstants.connectTotalTimeout.inSeconds}s',
        );
      }

      try {
        if (device.isConnected) {
          await device.disconnect();
        }
        await device.connect(
          timeout: remaining,
          autoConnect: false,
        );
        if (Platform.isAndroid) {
          await device.requestMtu(247);
        }
        await _discoverServices(device);
        await _enableNotifications();
        await Future<void>.delayed(const Duration(milliseconds: 500));
        _listenConnectionState(device);
        return;
      } catch (error) {
        lastError = error;
        debugPrint('LW009 connect attempt ${attempt + 1} failed: $error');
        if (attempt < Lw009ProtocolConstants.connectMaxAttempts - 1) {
          await Future<void>.delayed(
            const Duration(milliseconds: Lw009ProtocolConstants.connectRetryDelayMs),
          );
        }
      }
    }

    throw lastError ?? Exception('Connection failed');
  }

  Future<void> disconnect() async {
    await _clearSubscriptions();
    final device = _device;
    _device = null;
    if (device != null && device.isConnected) {
      await device.disconnect();
    }
  }

  Future<bool> verifyPassword(String password) async {
    final characteristic = _requireCharacteristic(_passwordChar, 'password');
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw009ProtocolCodec.buildPasswordFrame(password),
      paramKey: Lw009ProtocolConstants.passwordCmd,
      matcher: Lw009ProtocolCodec.isPasswordSuccess,
    );
    return Lw009ProtocolCodec.isPasswordSuccess(response);
  }

  Future<Lw009ParamResult> readParam({
    required int paramKey,
    bool packet = false,
  }) async {
    final characteristic = _requireCharacteristic(_paramsChar, 'params');
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw009ProtocolCodec.buildReadFrame(
        paramKey: paramKey,
        packet: packet,
      ),
      paramKey: paramKey,
    );
    final parsed = Lw009ProtocolCodec.parseReadResponse(response);
    if (parsed == null) {
      throw Lw009ProtocolException(
        'Invalid read response for 0x${paramKey.toRadixString(16)}',
      );
    }
    return Lw009ParamResult(
      paramKey: parsed.paramKey,
      data: parsed.data,
      raw: response,
    );
  }

  Future<bool> writeParam({
    required int paramKey,
    required List<int> data,
    bool packet = false,
    int packetCount = 1,
    int packetIndex = 0,
  }) async {
    final characteristic = _requireCharacteristic(_paramsChar, 'params');
    final response = await _sendFrame(
      characteristic: characteristic,
      payload: Lw009ProtocolCodec.buildWriteFrame(
        paramKey: paramKey,
        data: data,
        packet: packet,
        packetCount: packetCount,
        packetIndex: packetIndex,
      ),
      paramKey: paramKey,
      matcher: (value) => Lw009ProtocolCodec.isWriteSuccess(value, paramKey),
    );
    return Lw009ProtocolCodec.isWriteSuccess(response, paramKey);
  }

  Future<String> readDeviceInfoString(
    BluetoothCharacteristic characteristic, {
    required String name,
  }) async {
    final value = await characteristic.read();
    Lw009ProtocolLogger.logGattRead(name: name, value: value);
    return String.fromCharCodes(value.where((b) => b != 0)).trim();
  }

  Future<String> readModelNumber() => readDeviceInfoString(
        _requireCharacteristic(_modelNumberChar, 'model number'),
        name: 'modelNumber',
      );
  Future<String> readSerialNumber() => readDeviceInfoString(
        _requireCharacteristic(_serialNumberChar, 'serial number'),
        name: 'serialNumber',
      );
  Future<String> readFirmwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_firmwareRevisionChar, 'firmware revision'),
        name: 'firmwareRevision',
      );
  Future<String> readHardwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_hardwareRevisionChar, 'hardware revision'),
        name: 'hardwareRevision',
      );
  Future<String> readSoftwareRevision() => readDeviceInfoString(
        _requireCharacteristic(_softwareRevisionChar, 'software revision'),
        name: 'softwareRevision',
      );
  Future<String> readManufacturerName() => readDeviceInfoString(
        _requireCharacteristic(_manufacturerNameChar, 'manufacturer name'),
        name: 'manufacturerName',
      );

  Future<void> _discoverServices(BluetoothDevice device) async {
    final services = await device.discoverServices();
    final deviceInfo = _findService(services, Lw009Uuids.deviceInfoService);
    final custom = _findService(services, Lw009Uuids.customService);

    if (deviceInfo == null) {
      throw Lw009ProtocolException('Device Information Service not found');
    }
    if (custom == null) {
      throw Lw009ProtocolException('Custom service 0xAA00 not found');
    }

    _modelNumberChar = _findCharacteristic(deviceInfo, Lw009Uuids.modelNumber);
    _serialNumberChar = _findCharacteristic(deviceInfo, Lw009Uuids.serialNumber);
    _firmwareRevisionChar = _findCharacteristic(deviceInfo, Lw009Uuids.firmwareRevision);
    _hardwareRevisionChar = _findCharacteristic(deviceInfo, Lw009Uuids.hardwareRevision);
    _softwareRevisionChar = _findCharacteristic(deviceInfo, Lw009Uuids.softwareRevision);
    _manufacturerNameChar = _findCharacteristic(deviceInfo, Lw009Uuids.manufacturerName);

    _passwordChar = _findCharacteristic(custom, Lw009Uuids.password);
    _disconnectChar = _findCharacteristic(custom, Lw009Uuids.disconnectNotify);
    _paramsChar = _findCharacteristic(custom, Lw009Uuids.params);
    _slaveNotifyChar = _findCharacteristic(custom, Lw009Uuids.slaveNotify);

    if (_passwordChar == null || _paramsChar == null || _disconnectChar == null) {
      throw Lw009ProtocolException('Required custom characteristics not found');
    }
  }

  Future<void> _enableNotifications() async {
    await _subscribeCharacteristic(_passwordChar!, 'password');
    await _subscribeCharacteristic(_disconnectChar!, 'disconnect');
    await _subscribeCharacteristic(_paramsChar!, 'params');
    if (_slaveNotifyChar != null) {
      await _subscribeCharacteristic(_slaveNotifyChar!, 'slaveNotify');
    }
  }

  Future<void> _subscribeCharacteristic(
    BluetoothCharacteristic characteristic,
    String key,
  ) async {
    await characteristic.setNotifyValue(true);
    await _notifySubscriptions[key]?.cancel();
    _notifySubscriptions[key] = characteristic.onValueReceived.listen(
      (value) => _handleNotification(key, value),
    );
  }

  void _handleNotification(String key, List<int> value) {
    if (value.isEmpty) {
      return;
    }

    if (key == 'disconnect') {
      Lw009ProtocolLogger.logDisconnectNotify(value);
      _pendingDisconnectType = Lw009DisconnectEvent.parseDisconnectType(value);
      return;
    }

    if (key == 'slaveNotify') {
      Lw009ProtocolLogger.logRx(channel: key, payload: value);
      final event = Lw009DataCodec.parseSlaveNotify(value);
      if (event != null) {
        _slaveNotifyController.add(event);
      }
      return;
    }

    if (value[0] == Lw009ProtocolConstants.headPacket) {
      Lw009ProtocolLogger.logRx(channel: key, payload: value, partialPacket: true);
      final requestKey = _requestKeyFromPacket(value);
      _packetBuffers.putIfAbsent(requestKey, () => []).add(value);
      final packets = _packetBuffers[requestKey]!;
      final expectedCount = value[3];
      if (packets.length >= expectedCount) {
        final merged = Lw009ProtocolCodec.reassemblePacketResponses(packets);
        _packetBuffers.remove(requestKey);
        Lw009ProtocolLogger.logRx(channel: key, payload: merged);
        _completeRequest(requestKey, merged);
      }
      return;
    }

    Lw009ProtocolLogger.logRx(channel: key, payload: value);
    final requestKey = _requestKeyFromFrame(value);
    _completeRequest(requestKey, value);
  }

  Future<List<int>> _sendFrame({
    required BluetoothCharacteristic characteristic,
    required List<int> payload,
    required int paramKey,
    bool Function(List<int> value)? matcher,
  }) {
    return _enqueueRequest(() async {
      final requestKey = _requestKey(paramKey);
      final completer = Completer<List<int>>();
      _pendingRequests[requestKey] = completer;

      try {
        Lw009ProtocolLogger.logTx(
          channel: _channelNameForCharacteristic(characteristic),
          paramKey: paramKey,
          payload: payload,
        );
        final withoutResponse = _shouldWriteWithoutResponse(characteristic);
        await characteristic.write(payload, withoutResponse: withoutResponse);
        final response = await completer.future.timeout(
          Lw009ProtocolConstants.requestTimeout,
          onTimeout: () {
            Lw009ProtocolLogger.logError('Request timeout for $requestKey');
            throw Lw009ProtocolTimeoutException(requestKey);
          },
        );
        if (matcher != null && !matcher(response)) {
          Lw009ProtocolLogger.logError('Unexpected response for $requestKey');
          throw Lw009ProtocolException('Unexpected response for $requestKey');
        }
        return response;
      } finally {
        _pendingRequests.remove(requestKey);
        _packetBuffers.remove(requestKey);
      }
    });
  }

  Future<T> _enqueueRequest<T>(Future<T> Function() action) {
    final task = _requestChain.then((_) => action());
    _requestChain = task.then((_) {}, onError: (_) {});
    return task;
  }

  bool _shouldWriteWithoutResponse(BluetoothCharacteristic characteristic) {
    final properties = characteristic.properties;
    if (properties.write) {
      return false;
    }
    return properties.writeWithoutResponse;
  }

  void _completeRequest(String requestKey, List<int> value) {
    final completer = _pendingRequests[requestKey];
    if (completer != null && !completer.isCompleted) {
      completer.complete(value);
    }
  }

  BluetoothService? _findService(List<BluetoothService> services, String uuid) {
    final target = Guid(uuid);
    for (final service in services) {
      if (service.uuid == target) {
        return service;
      }
    }
    return null;
  }

  BluetoothCharacteristic? _findCharacteristic(
    BluetoothService service,
    String uuid,
  ) {
    final target = Guid(uuid);
    for (final characteristic in service.characteristics) {
      if (characteristic.uuid == target) {
        return characteristic;
      }
    }
    return null;
  }

  BluetoothCharacteristic _requireCharacteristic(
    BluetoothCharacteristic? characteristic,
    String name,
  ) {
    if (characteristic == null) {
      throw Lw009ProtocolException('$name characteristic unavailable');
    }
    return characteristic;
  }

  String _channelNameForCharacteristic(BluetoothCharacteristic characteristic) {
    if (identical(characteristic, _passwordChar)) return 'password';
    if (identical(characteristic, _paramsChar)) return 'params';
    if (identical(characteristic, _slaveNotifyChar)) return 'slaveNotify';
    return characteristic.uuid.toString();
  }

  String _requestKey(int paramKey) => paramKey.toRadixString(16);

  String _requestKeyFromFrame(List<int> value) {
    if (value.length < 3) {
      return 'unknown';
    }
    return _requestKey(value[2]);
  }

  String _requestKeyFromPacket(List<int> value) {
    if (value.length < 3) {
      return 'unknown';
    }
    return _requestKey(value[2]);
  }

  void _listenConnectionState(BluetoothDevice device) {
    _connectionStateSubscription?.cancel();
    _connectionStateSubscription = device.connectionState.listen((state) {
      if (state == BluetoothConnectionState.disconnected) {
        final type = _pendingDisconnectType;
        _pendingDisconnectType = null;
        if (type != null) {
          _disconnectController.add(Lw009DisconnectEvent.fromType(type));
        } else {
          _disconnectController.add(Lw009DisconnectEvent.generic);
        }
      }
    });
  }

  Future<void> _clearSubscriptions() async {
    _pendingDisconnectType = null;
    await _connectionStateSubscription?.cancel();
    _connectionStateSubscription = null;
    for (final subscription in _notifySubscriptions.values) {
      await subscription.cancel();
    }
    _notifySubscriptions.clear();
    for (final completer in _pendingRequests.values) {
      if (!completer.isCompleted) {
        completer.completeError(
          Lw009ProtocolException('Connection closed'),
        );
      }
    }
    _pendingRequests.clear();
    _packetBuffers.clear();
  }
}

class Lw009ParamResult {
  const Lw009ParamResult({
    required this.paramKey,
    required this.data,
    required this.raw,
  });

  final int paramKey;
  final List<int> data;
  final List<int> raw;
}

class Lw009ProtocolException implements Exception {
  Lw009ProtocolException(this.message);

  final String message;

  @override
  String toString() => 'Lw009ProtocolException: $message';
}

class Lw009ProtocolTimeoutException extends TimeoutException {
  Lw009ProtocolTimeoutException(String requestKey)
      : super(requestKey, Lw009ProtocolConstants.requestTimeout);

  static const userMessage = 'Failed';
}
