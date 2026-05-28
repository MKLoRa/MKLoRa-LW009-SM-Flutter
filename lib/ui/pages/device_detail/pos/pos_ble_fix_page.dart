import 'package:flutter/material.dart';

import '../../../../../ble/lw009.dart';
import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ble/lw009_protocol_named_api.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';
import 'filter/filter_adv_name_page.dart';
import 'filter/filter_mac_page.dart';
import 'filter/filter_raw_data_page.dart';

class PosBleFixPage extends StatefulWidget {
  const PosBleFixPage({super.key, required this.session});
  final Lw009DeviceSession session;
  @override
  State<PosBleFixPage> createState() => _PosBleFixPageState();
}

class _PosBleFixPageState extends State<PosBleFixPage> {
  final _scanTime = TextEditingController();
  final _beaconCount = TextEditingController();
  int _relationshipIndex = 0;
  double _rssi = -127;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readBleScanTime(),
        api.readPayloadBeaconCount(),
        api.readFilterRssi(),
        api.readFilterRelationship(),
      ]);
      if (!mounted) return;
      _scanTime.text = Lw009ParamHelpers.uint8(results[0].data).toString();
      _beaconCount.text = Lw009ParamHelpers.uint8(results[1].data).toString();
      _rssi = Lw009ParamHelpers.byte0(results[2].data, defaultValue: -127).toDouble();
      _relationshipIndex = Lw009ParamHelpers.uint8(results[3].data).clamp(0, 6);
      setState(() {});
    });
  }

  Future<void> _save() async {
    final scanTime = int.tryParse(_scanTime.text.trim());
    final beaconCount = int.tryParse(_beaconCount.text.trim());
    if (scanTime == null ||
        scanTime < 1 ||
        scanTime > 10 ||
        beaconCount == null ||
        beaconCount < 1 ||
        beaconCount > 15) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      }
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final ok = (await Future.wait([
        api.writeBleScanTime([scanTime]),
        api.writePayloadBeaconCount([beaconCount]),
        api.writeFilterRssi([_rssi.round()]),
        api.writeFilterRelationship([_relationshipIndex]),
      ])).every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _scanTime.dispose();
    _beaconCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Bluetooth Fix',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'BLE Scan Time',
              child: SettingsTextField(controller: _scanTime, hint: '1~10', suffix: 's'),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Beacon Count',
              child: SettingsTextField(controller: _beaconCount, hint: '1~15'),
            ),
          ),
          SettingsCard(
            child: SettingsSliderRow(
              label: 'RSSI Filter',
              value: _rssi + 127,
              min: 0,
              max: 127,
              suffix: '${_rssi.round()}dBm',
              onChanged: (v) => setState(() => _rssi = v - 127),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Filter Relationship',
              child: BlueValueButton(
                text: Lw009OptionLists.filterRelationship[_relationshipIndex],
                onTap: () async {
                  final i = await showBottomPicker(
                    context: context,
                    options: Lw009OptionLists.filterRelationship,
                    selectedIndex: _relationshipIndex,
                  );
                  if (i != null) setState(() => _relationshipIndex = i);
                },
              ),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Filter by MAC',
              onTap: () => pushDetailPage(context, FilterMacPage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Filter by ADV Name',
              onTap: () => pushDetailPage(context, FilterAdvNamePage(session: widget.session)),
            ),
          ),
          SettingsCard(
            child: SettingsNavRow(
              title: 'Filter by Raw Data',
              onTap: () => pushDetailPage(context, FilterRawDataPage(session: widget.session)),
            ),
          ),
        ],
      ),
    );
  }
}
