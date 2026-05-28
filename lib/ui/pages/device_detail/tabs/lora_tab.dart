import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../ble/lw009.dart';
import '../../../../../ble/lw009_data_codec.dart';
import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ble/lw009_param_key.dart';
import '../../../../../ble/lw009_protocol_named_api.dart';
import '../../../../../ui/theme/device_detail_theme.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/common_confirm_dialog.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../../../../../viewmodels/ble_scan_view_model.dart';
import '../lora/lora_app_setting_page.dart';
import '../lora/lora_conn_setting_page.dart';
import '../pos/pos_ble_fix_page.dart';

class LoRaTab extends StatefulWidget {
  const LoRaTab({super.key, required this.session});

  final Lw009DeviceSession session;

  @override
  State<LoRaTab> createState() => LoRaTabState();
}

class LoRaTabState extends State<LoRaTab> {
  String _status = '-';
  String _summary = '-';

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final region = await api.readLoraRegion();
        final mode = await api.readLoraMode();
        final status = await api.readLoraNetworkStatus();
        if (!mounted) return;
        setState(() {
          _status = Lw009ParamHelpers.uint8(status.data) == 1 ? 'Connected' : 'Connecting';
          final regionIndex =
              Lw009OptionLists.regionDeviceToPicker(Lw009ParamHelpers.uint8(region.data));
          final modeIndex = Lw009ParamHelpers.uint8(mode.data) - 1;
          final regionLabel = regionIndex >= 0 && regionIndex < Lw009OptionLists.loraRegions.length
              ? Lw009OptionLists.loraRegions[regionIndex]
              : 'EU868';
          final modeLabel = modeIndex >= 0 && modeIndex < Lw009OptionLists.loraUploadMode.length
              ? Lw009OptionLists.loraUploadMode[modeIndex]
              : 'OTAA';
          _summary = '$modeLabel/$regionLabel/ClassA';
        });
      },
      showOverlay: showOverlay,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          margin: EdgeInsets.zero,
          child: SettingsLabelRow(
            label: 'LoRaWAN Status',
            child: Text(
              _status,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: DeviceDetailTheme.textPrimary,
              ),
            ),
          ),
        ),
        const SettingsDivider(),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Connection Setting',
            trailing: _summary,
            onTap: () async {
              await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => LoRaConnSettingPage(session: widget.session),
                ),
              );
              if (mounted) await load();
            },
          ),
        ),
        SettingsCard(
          child: SettingsNavRow(
            title: 'Application Setting',
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => LoRaAppSettingPage(session: widget.session),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ParkingTab extends StatefulWidget {
  const ParkingTab({super.key, required this.session, required this.onSaveReady});

  final Lw009DeviceSession session;
  final void Function(Future<bool> Function() save) onSaveReady;

  @override
  State<ParkingTab> createState() => ParkingTabState();
}

class ParkingTabState extends State<ParkingTab> {
  static const _modes = [
    'Magnetic Sensor Only',
    'Radar Only',
    'Joint Detection(Magnetic&Radar)',
  ];
  static const _sensitivities = ['1', '2', '3', '4', '5', '6', '7'];
  static const _switches = ['OFF', 'ON'];

  int _modeIndex = 2;
  int _sensitivityIndex = 3;
  int _parkingReportIndex = 1;
  int _beaconReportIndex = 0;
  final _durationController = TextEditingController();
  final _confirmDurationController = TextEditingController();
  StreamSubscription<Lw009SlaveNotifyEvent>? _slaveSub;

  @override
  void initState() {
    super.initState();
    widget.onSaveReady(_save);
    _slaveSub = widget.session.client.slaveNotifyEvents.listen(_onSlaveNotify);
  }

  void _onSlaveNotify(Lw009SlaveNotifyEvent event) async {
    if (event.paramKey != Lw009ParamKey.noParkingCalibrationResult.key) {
      return;
    }
    if (!mounted) return;
    final success = event.data.isNotEmpty && event.data[0] == 1;
    if (!success) {
      final retry = await showCommonConfirmDialog(
        context: context,
        message: 'Calibration failed!',
        confirmText: 'Try again',
        cancelText: 'OK',
        actionColor: BleScanViewModel.titleBarColor,
      );
      if (retry && mounted) {
        await _calibrate();
      }
      return;
    }
    await showCommonConfirmDialog(
      context: context,
      message: 'Calibration successful!',
      confirmText: 'OK',
      actionColor: BleScanViewModel.titleBarColor,
      showCancel: false,
    );
  }

  Future<void> load({bool showOverlay = true}) async {
    await runWithBleLoading(
      context,
      () async {
        final api = widget.session.protocol;
        final mode = await api.readParkingDetectionMode();
        final sensitivity = await api.readParkingDetectionSensitivity();
        final duration = await api.readParkingDetectionDuration();
        final confirm = await api.readParkingDetectionConfirmDuration();
        final payload = await api.readParkingDetectionPayloadType();
        if (!mounted) return;
        setState(() {
          _modeIndex = Lw009ParamHelpers.uint8(mode.data).clamp(0, 2);
          _sensitivityIndex =
              (Lw009ParamHelpers.uint8(sensitivity.data) - 1).clamp(0, 6);
          _durationController.text = Lw009ParamHelpers.uint8(duration.data).toString();
          _confirmDurationController.text =
              Lw009ParamHelpers.uint8(confirm.data).toString();
          _parkingReportIndex =
              Lw009DataCodec.parseParkingDetectionPayloadType(payload.data);
          _beaconReportIndex =
              Lw009DataCodec.parseBeaconPayloadType(payload.data);
        });
      },
      showOverlay: showOverlay,
    );
  }

  Future<bool> _save() async {
    final duration = int.tryParse(_durationController.text.trim());
    final confirm = int.tryParse(_confirmDurationController.text.trim());
    if (duration == null || duration < 1 || duration > 60) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parking detection duration must be 1~60')),
        );
      }
      return false;
    }
    if (confirm == null || confirm < 1 || confirm > 60) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Confirm duration must be 1~60')),
        );
      }
      return false;
    }
    if (_parkingReportIndex == 0 && _beaconReportIndex == 0) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Parking and beacon report cannot both be OFF')),
        );
      }
      return false;
    }
    final api = widget.session.protocol;
    final results = await Future.wait([
      api.writeParkingDetectionMode([_modeIndex]),
      api.writeParkingDetectionSensitivity([_sensitivityIndex + 1]),
      api.writeParkingDetectionDuration([duration]),
      api.writeParkingDetectionConfirmDuration([confirm]),
      api.writeParkingDetectionPayloadType(
        Lw009DataCodec.encodeParkingDetectionPayloadType(
          _parkingReportIndex,
          _beaconReportIndex,
        ),
      ),
    ]);
    return results.every((r) => r);
  }

  Future<void> _calibrate() async {
    await runWithBleLoading(
      context,
      () => widget.session.protocol.writeNoParkingCalibrationEmpty(),
    );
  }

  Future<void> _pickMode() async {
    final index = await showBottomPicker(
      context: context,
      options: _modes,
      selectedIndex: _modeIndex,
    );
    if (index != null) setState(() => _modeIndex = index);
  }

  Future<void> _pickSensitivity() async {
    final index = await showBottomPicker(
      context: context,
      options: _sensitivities,
      selectedIndex: _sensitivityIndex,
    );
    if (index != null) setState(() => _sensitivityIndex = index);
  }

  Future<void> _pickParkingReport() async {
    final index = await showBottomPicker(
      context: context,
      options: _switches,
      selectedIndex: _parkingReportIndex,
    );
    if (index != null) setState(() => _parkingReportIndex = index);
  }

  Future<void> _pickBeaconReport() async {
    final index = await showBottomPicker(
      context: context,
      options: _switches,
      selectedIndex: _beaconReportIndex,
    );
    if (index != null) setState(() => _beaconReportIndex = index);
  }

  @override
  void dispose() {
    _slaveSub?.cancel();
    _durationController.dispose();
    _confirmDurationController.dispose();
    super.dispose();
  }

  static const _hintStyle = TextStyle(
    fontSize: 12,
    color: Color(0xFF666666),
    height: 1.2,
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        SettingsCard(
          child: Column(
            children: [
              SettingsLabelRow(
                label: 'Detection Alogorithms',
                child: BlueValueButton(text: _modes[_modeIndex], onTap: _pickMode),
              ),
              const SettingsDivider(),
              SettingsLabelRow(
                label: 'Detection Sensitivity',
                child: BlueValueButton(
                  text: _sensitivities[_sensitivityIndex],
                  onTap: _pickSensitivity,
                ),
              ),
            ],
          ),
        ),
        SettingsCard(
          child: Column(
            children: [
              SettingsLabelRow(
                label: 'Parking Detection Cycle',
                child: SettingsTextField(
                  controller: _durationController,
                  hint: '1-60',
                  maxLength: 2,
                  width: 80,
                  suffix: 's',
                ),
              ),
              const SettingsDivider(),
              SettingsLabelRow(
                label: 'Detection Confirmation Duration',
                child: SettingsTextField(
                  controller: _confirmDurationController,
                  hint: '1-60',
                  maxLength: 2,
                  width: 80,
                  suffix: 's',
                ),
              ),
            ],
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsLabelRow(
                label: 'No Parking Calibration',
                child: BlueValueButton(text: 'Calibra', onTap: _calibrate),
              ),
              const SizedBox(height: 10),
              const Text(
                '*Please ensure that there is no obstruction above the device and the parking space before \'No Parking Calibration\'..',
                style: _hintStyle,
              ),
            ],
          ),
        ),
        SettingsCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SettingsLabelRow(
                label: 'Bluetooth Beacon Report Switch',
                child: BlueValueButton(
                  text: _switches[_beaconReportIndex],
                  onTap: _pickBeaconReport,
                ),
              ),
              const SettingsDivider(),
              SettingsLabelRow(
                label: 'Independent Parking Data Report',
                child: BlueValueButton(
                  text: _switches[_parkingReportIndex],
                  onTap: _pickParkingReport,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                '*Beacon data is a separate payload. When \'Bluetooth Beacon Report Switch\' is on, did normal parking data need to be reported separately?',
                style: _hintStyle,
              ),
              const SettingsDivider(),
              SettingsNavRow(
                title: 'Bluetooth Filter Settings',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => PosBleFixPage(session: widget.session),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
