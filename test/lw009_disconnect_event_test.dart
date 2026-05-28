import 'package:flutter_test/flutter_test.dart';
import 'package:lw009sm_flutter/ble/lw009_disconnect_event.dart';

void main() {
  test('parseDisconnectType reads LW009 5-byte notify frame', () {
    expect(
      Lw009DisconnectEvent.parseDisconnectType([0xED, 0x02, 0x01, 0x01, 0x02]),
      2,
    );
  });

  test('fromType maps password change disconnect copy', () {
    final event = Lw009DisconnectEvent.fromType(2);
    expect(event.title, 'Change Password');
    expect(
      event.message,
      'Password changed successfully!Please reconnect the device.',
    );
    expect(event.confirmText, 'OK');
  });
}
