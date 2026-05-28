import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../ble/lw009_device_session.dart';
import '../../../../../ble/lw009_option_lists.dart';
import '../../../../../ble/lw009_param_helpers.dart';
import '../../../../../ble/lw009_protocol_named_api.dart';
import '../../../../../ui/widgets/ble_loading_overlay.dart';
import '../../../../../ui/widgets/ble_password_dialog.dart';
import '../../../../../ui/widgets/device_detail/bottom_picker_dialog.dart';
import '../../../../../ui/widgets/device_detail/settings_widgets.dart';
import '../device_detail_utils.dart';

class BleSettingsPage extends StatefulWidget {
  const BleSettingsPage({super.key, required this.session});
  final Lw009DeviceSession session;

  @override
  State<BleSettingsPage> createState() => _BleSettingsPageState();
}

class _BleSettingsPageState extends State<BleSettingsPage> {
  final _advName = TextEditingController();
  final _interval = TextEditingController();
  final _timeout = TextEditingController();
  bool _passwordVerify = false;
  int _txPowerIndex = 6;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final results = await Future.wait([
        api.readAdvName(),
        api.readAdvInterval(),
        api.readAdvTxPower(),
        api.readAdvTimeout(),
        api.readPasswordVerifyEnable(),
      ]);
      if (!mounted) return;
      _advName.text = Lw009ParamHelpers.bytesToString(results[0].data);
      _interval.text = Lw009ParamHelpers.uint8(results[1].data).toString();
      final txPower = Lw009ParamHelpers.byte0(results[2].data);
      _txPowerIndex = Lw009OptionLists.txPowerLevels.indexOf(txPower);
      if (_txPowerIndex < 0) _txPowerIndex = 6;
      _timeout.text = Lw009ParamHelpers.uint8(results[3].data).toString();
      _passwordVerify = Lw009ParamHelpers.uint8(results[4].data) == 1;
      setState(() {});
    });
  }

  bool _validate() {
    final interval = int.tryParse(_interval.text.trim());
    if (interval == null || interval < 1 || interval > 100) return false;
    final timeout = int.tryParse(_timeout.text.trim());
    return timeout != null && timeout >= 1 && timeout <= 60;
  }

  Future<void> _save() async {
    if (!_validate()) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Para error!')));
      return;
    }
    await runWithBleLoading(context, () async {
      final api = widget.session.protocol;
      final interval = int.parse(_interval.text.trim());
      final writes = await Future.wait([
        api.writeAdvName(utf8.encode(_advName.text)),
        api.writeAdvInterval([interval]),
        api.writeAdvTxPower([Lw009OptionLists.txPowerLevels[_txPowerIndex]]),
        api.writeAdvTimeout([int.parse(_timeout.text.trim())]),
        api.writePasswordVerifyEnable([_passwordVerify ? 1 : 0]),
      ]);
      final ok = writes.every((r) => r);
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  Future<void> _changePassword() async {
    if (!_passwordVerify) return;
    final password = await showBlePasswordDialog(context: context);
    if (password == null || !mounted) return;
    await runWithBleLoading(context, () async {
      final ok = await widget.session.protocol.writePassword(utf8.encode(password));
      if (mounted) await saveWithToast(context, () async => ok);
    });
  }

  @override
  void dispose() {
    _advName.dispose();
    _interval.dispose();
    _timeout.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'BLE Settings',
      showSave: true,
      onSave: _save,
      body: ListView(
        padding: const EdgeInsets.all(10),
        children: [
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Adv Name',
              child: SettingsTextField(controller: _advName, hint: '0~16', maxLength: 16),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Adv Interval',
              child: SettingsTextField(
                controller: _interval,
                hint: '1~100',
                maxLength: 3,
                width: 80,
                suffix: 'x100ms',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Adv Timeout',
              child: SettingsTextField(
                controller: _timeout,
                hint: '1~60',
                maxLength: 2,
                width: 80,
                suffix: 'min',
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              ),
            ),
          ),
          SettingsCard(
            child: SettingsLabelRow(
              label: 'Adv TX Power',
              child: BlueValueButton(
                text: '${Lw009OptionLists.txPowerLevels[_txPowerIndex]}dBm',
                onTap: () async {
                  final labels = Lw009OptionLists.txPowerLevels
                      .map((v) => '${v}dBm')
                      .toList();
                  final index = await showBottomPicker(
                    context: context,
                    options: labels,
                    selectedIndex: _txPowerIndex,
                  );
                  if (index != null) setState(() => _txPowerIndex = index);
                },
              ),
            ),
          ),
          SettingsCard(
            child: Column(
              children: [
                SettingsSwitchRow(
                  label: 'Password Verify',
                  value: _passwordVerify,
                  onChanged: (v) => setState(() => _passwordVerify = v),
                ),
                if (_passwordVerify) ...[
                  const SettingsDivider(),
                  SettingsNavRow(title: 'Change Password', onTap: _changePassword),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
