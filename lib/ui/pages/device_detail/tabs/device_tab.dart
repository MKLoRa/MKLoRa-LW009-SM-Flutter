import 'package:flutter/material.dart';

import '../../../../../ble/lw009.dart';
import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../../viewmodels/ble_scan_view_model.dart';
import '../device/on_off_settings_page.dart';
import '../device/system_info_page.dart';

class DeviceTab extends StatefulWidget {
  const DeviceTab({super.key, required this.session, required this.onSaveReady});

  final Lw009DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<DeviceTab> createState() => DeviceTabState();
}

class DeviceTabState extends State<DeviceTab> {
  int _timeZoneIndex = 40;
  bool _lowPowerPayload = true;

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
  }

  Future<void> reload({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final timeZone = await api.readTimeZone();
        final payload = await api.readLowPowerPayloadEnable();
        if (!mounted) return;
        setState(() {
          _timeZoneIndex = Lw009ParamHelpers.timeZoneIndexFromBytes(timeZone.data);
          _lowPowerPayload = Lw009ParamHelpers.uint8(payload.data) == 1;
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> _save() async {
    final api = widget.session.protocol;
    final results = await Future.wait([
      api.writeTimeZone(Lw009ParamHelpers.timeZoneBytesFromIndex(_timeZoneIndex)),
      api.writeLowPowerPayloadEnable([_lowPowerPayload ? 1 : 0]),
    ]);
    return results.every((r) => r);
  }

  Future<void> _pickTimeZone() async {
    final zones = Lw009OptionLists.timeZones();
    final index = await showBottomPicker(
      context: context,
      options: zones,
      selectedIndex: _timeZoneIndex,
    );
    if (index != null) setState(() => _timeZoneIndex = index);
  }

  Future<void> _factoryReset() async {
    final ok = await showCommonConfirmDialog(
      context: context,
      message: 'After factory reset, all the data will be reset to factory values.',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
    );
    if (!ok || !mounted) return;
    await runWithBleLoading(context, () => widget.session.protocol.writeResetEmpty());
  }

  @override
  Widget build(BuildContext context) {
    final zones = Lw009OptionLists.timeZones();
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: SettingsLabelRow(
            label: 'Current Time Zone',
            child: BlueValueButton(
              text: zones[_timeZoneIndex.clamp(0, zones.length - 1)],
              onTap: _pickTimeZone,
            ),
          ),
        ),
        SettingsCard(
          child: SettingsCheckboxRow(
            label: 'Low-power Payload',
            value: _lowPowerPayload,
            onChanged: (v) => setState(() => _lowPowerPayload = v ?? false),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'On/Off Settings',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => OnOffSettingsPage(session: widget.session),
              ),
            ),
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Device Information',
            onTap: () async {
              final result = await Navigator.of(context).push<SystemInfoDfuResult>(
                MaterialPageRoute(
                  builder: (_) => SystemInfoPage(session: widget.session),
                ),
              );
              if (!context.mounted) return;
              if (result == SystemInfoDfuResult.success ||
                  result == SystemInfoDfuResult.failed) {
                Navigator.of(context).pop(true);
              }
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Factory Reset',
            onTap: _factoryReset,
          ),
        ),
      ],
    );
  }
}
