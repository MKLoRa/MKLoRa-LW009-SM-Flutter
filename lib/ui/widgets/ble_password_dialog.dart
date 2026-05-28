import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../viewmodels/ble_scan_view_model.dart';

/// Shows a password entry dialog for device connection. Returns the entered
/// password on success, or null if the user cancels.
Future<String?> showBlePasswordDialog({
  required BuildContext context,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final controller = TextEditingController();
      const dividerColor = Color(0xFFE0E0E0);

      void showMessage(String message) {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(message),
          ),
        );
      }

      void onConfirm() {
        final password = controller.text;
        if (password.isEmpty) {
          showMessage('Password cannot be empty!');
          return;
        }
        if (password.length != 8) {
          showMessage('The password should be 8 characters');
          return;
        }
        Navigator.of(dialogContext).pop(password);
      }

      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 260),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Please enter password',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      maxLength: 8,
                      buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                          null,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[ -~]')),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'The password is 8 character',
                        hintStyle: TextStyle(color: Color(0xFFBDBDBD)),
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                        ),
                        focusedBorder: UnderlineInputBorder(
                          borderSide: BorderSide(
                            color: BleScanViewModel.titleBarColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                      onSubmitted: (_) => onConfirm(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, thickness: 1, color: dividerColor),
              SizedBox(
                height: 44,
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(6),
                        ),
                        onTap: () => Navigator.of(dialogContext).pop(),
                        child: const Center(
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: BleScanViewModel.titleBarColor,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const VerticalDivider(
                      width: 1,
                      thickness: 1,
                      color: dividerColor,
                    ),
                    Expanded(
                      child: InkWell(
                        borderRadius: const BorderRadius.only(
                          bottomRight: Radius.circular(6),
                        ),
                        onTap: onConfirm,
                        child: const Center(
                          child: Text(
                            'OK',
                            style: TextStyle(
                              color: BleScanViewModel.titleBarColor,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Shows the change-password dialog used in BLE Settings. Returns the new
/// password on success, or null if the user cancels.
Future<String?> showBleChangePasswordDialog({
  required BuildContext context,
}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => _BleChangePasswordDialog(
      parentContext: context,
    ),
  );
}

class _BleChangePasswordDialog extends StatefulWidget {
  const _BleChangePasswordDialog({required this.parentContext});

  final BuildContext parentContext;

  @override
  State<_BleChangePasswordDialog> createState() => _BleChangePasswordDialogState();
}

class _BleChangePasswordDialogState extends State<_BleChangePasswordDialog> {
  static const _dividerColor = Color(0xFFE0E0E0);
  static const _hintStyle = TextStyle(color: Color(0xFFBDBDBD));

  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  var _confirmEnabled = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(widget.parentContext).clearSnackBars();
    ScaffoldMessenger.of(widget.parentContext).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(message),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: _hintStyle,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(vertical: 8),
      enabledBorder: const UnderlineInputBorder(
        borderSide: BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: const UnderlineInputBorder(
        borderSide: BorderSide(
          color: BleScanViewModel.titleBarColor,
          width: 1.5,
        ),
      ),
    );
  }

  void _updateConfirmEnabled() {
    final enabled =
        _passwordController.text.isNotEmpty || _confirmController.text.isNotEmpty;
    if (enabled != _confirmEnabled) {
      setState(() => _confirmEnabled = enabled);
    }
  }

  void _onConfirm() {
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    if (password.length != 8 || confirm.length != 8) {
      _showMessage('The password should be 8 characters.Please try again');
      return;
    }
    if (password != confirm) {
      _showMessage('Password do not match!Please try again.');
      return;
    }
    Navigator.of(context).pop(password);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 260),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Change password',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Note:The password should be 8 characters',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _passwordController,
                    autofocus: true,
                    maxLength: 8,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                        null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[ -~]')),
                    ],
                    decoration: _fieldDecoration('Enter new password'),
                    onChanged: (_) => _updateConfirmEnabled(),
                    onSubmitted: (_) => FocusScope.of(context).nextFocus(),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _confirmController,
                    maxLength: 8,
                    buildCounter: (_, {required currentLength, required isFocused, maxLength}) =>
                        null,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[ -~]')),
                    ],
                    decoration: _fieldDecoration('Enter new password again'),
                    onChanged: (_) => _updateConfirmEnabled(),
                    onSubmitted: (_) => _onConfirm(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, thickness: 1, color: _dividerColor),
            SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(6),
                      ),
                      onTap: () => Navigator.of(context).pop(),
                      child: const Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: BleScanViewModel.titleBarColor,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: _dividerColor,
                  ),
                  Expanded(
                    child: InkWell(
                      borderRadius: const BorderRadius.only(
                        bottomRight: Radius.circular(6),
                      ),
                      onTap: _confirmEnabled ? _onConfirm : null,
                      child: Center(
                        child: Text(
                          'OK',
                          style: TextStyle(
                            color: _confirmEnabled
                                ? BleScanViewModel.titleBarColor
                                : const Color(0xFFBDBDBD),
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
