class Lw009DisconnectEvent {
  const Lw009DisconnectEvent({
    required this.type,
    required this.message,
    this.title,
    this.confirmText = 'OK',
    this.fromNotification = true,
  });

  /// 0x01 password timeout, 0x02 password changed, 0x03 no data timeout,
  /// 0x04 reboot, 0x05 factory reset, 0 = generic disconnect.
  final int type;
  final String message;
  final String? title;
  final String confirmText;
  final bool fromNotification;

  /// Parses disconnect notify frame, e.g. `ED 02 01 01 02`.
  static int? parseDisconnectType(List<int> value) {
    if (value.length < 5) {
      return null;
    }
    final header = value[0];
    final flag = value[1];
    final cmd = value[2] & 0xFF;
    final length = value[3] & 0xFF;
    if (header != 0xED || flag != 0x02 || cmd != 0x01 || length != 0x01) {
      return null;
    }
    return value[4] & 0xFF;
  }

  factory Lw009DisconnectEvent.fromType(
    int type, {
    bool fromNotification = true,
  }) {
    return Lw009DisconnectEvent(
      type: type,
      title: titleForType(type),
      message: messageForType(type),
      confirmText: confirmTextForType(type),
      fromNotification: fromNotification,
    );
  }

  static String? titleForType(int type) {
    switch (type) {
      case 2:
        return 'Change Password';
      case 4:
        return 'Dismiss';
      case 5:
        return 'Factory Reset';
      default:
        return null;
    }
  }

  static String messageForType(int type) {
    switch (type) {
      case 1:
        return 'The device is disconnected!';
      case 2:
        return 'Password changed successfully!Please reconnect the device.';
      case 3:
        return 'No data communication for 3 minutes, the device is disconnected.';
      case 4:
        return 'Reboot successfully!\nPlease reconnect the device';
      case 5:
        return 'Factory reset successfully!\nPlease reconnect the device.';
      default:
        return 'The device disconnected!';
    }
  }

  static String confirmTextForType(int type) {
    if (type == 0) {
      return 'Exit';
    }
    return 'OK';
  }

  static const generic = Lw009DisconnectEvent(
    type: 0,
    title: 'Dismiss',
    message: 'The device disconnected!',
    confirmText: 'Exit',
    fromNotification: false,
  );
}
