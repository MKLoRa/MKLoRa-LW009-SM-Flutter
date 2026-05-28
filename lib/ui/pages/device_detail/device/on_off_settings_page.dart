import 'package:flutter/material.dart';

import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ble/lw009_protocol_named_api.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../../viewmodels/ble_scan_view_model.dart';
import '../device_detail_utils.dart';

class OnOffSettingsPage extends StatefulWidget {
  const OnOffSettingsPage({super.key, required this.session});
  final Lw009DeviceSession session;

  @override
  State<OnOffSettingsPage> createState() => _OnOffSettingsPageState();
}

class _OnOffSettingsPageState extends State<OnOffSettingsPage> {
  bool _shutdownPayload = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final shutdown = await widget.session.protocol.readShutdownPayloadEnable();
      if (!mounted) return;
      setState(() {
        _shutdownPayload = Lw009ParamHelpers.uint8(shutdown.data) == 1;
      });
    });
  }

  Future<void> _toggleShutdownPayload() async {
    final current = _shutdownPayload;
    final next = !current;
    setState(() => _shutdownPayload = next);
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writeShutdownPayloadEnable([next ? 1 : 0]);
      if (!mounted) return;
      if (!ok) {
        setState(() => _shutdownPayload = current);
        showProtocolResultToast(context, ok: false);
        return;
      }
      await _load();
      if (mounted) showProtocolResultToast(context, ok: true);
    });
  }

  Future<void> _powerOff() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      title: 'Warning!',
      message:
          'Are you sure to turn off the device? Please make sure the device has a button to turn on!',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(
      context,
      () => widget.session.protocol.writeCloseEmpty(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'ON/OFF Settings',
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            margin: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsSwitchRow(
                  label: 'Shut-Down Payload',
                  value: _shutdownPayload,
                  onChanged: (_) => _toggleShutdownPayload(),
                ),
                const SettingsDivider(),
                SettingsNavRow(
                  title: 'Power Off',
                  onTap: _powerOff,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
