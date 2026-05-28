import 'package:flutter/material.dart';

import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ble/lw009_protocol_named_api.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../general/ble_settings_page.dart';

class GeneralTab extends StatefulWidget {
  const GeneralTab({super.key, required this.session, required this.onSaveReady});

  final Lw009DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<GeneralTab> createState() => GeneralTabState();
}

class GeneralTabState extends State<GeneralTab> {
  final _heartbeatController = TextEditingController();

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final result = await widget.session.protocol.readHeartbeatInterval();
        if (!mounted) return;
        _heartbeatController.text =
            Lw009ParamHelpers.uint16(result.data).toString();
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> _save() async {
    final text = _heartbeatController.text.trim();
    final value = int.tryParse(text);
    if (value == null || value < 1 || value > 14400) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Heartbeat interval must be 1~14400 min')),
        );
      }
      return false;
    }
    return widget.session.protocol
        .writeHeartbeatInterval(Lw009ParamHelpers.uint16Bytes(value));
  }

  @override
  void dispose() {
    _heartbeatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsNavRow(
            title: 'BLE Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BleSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Heartbeat Interval',
            child: SettingsTextField(
              controller: _heartbeatController,
              hint: '1~14400',
              maxLength: 5,
              width: 100,
              suffix: 'min',
            ),
          ),
        ),
      ],
    );
  }
}
