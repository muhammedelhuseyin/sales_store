// lib/utils/dialog_helper.dart

import 'package:flutter/material.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

class DialogHelper {
  // Info Dialog
  static void showInfo(
    BuildContext context,
    String title,
    String description, {
    VoidCallback? onOkPress,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.info,
      animType: AnimType.rightSlide,
      title: title,
      desc: description,
      btnOkOnPress: onOkPress ?? () {},
    ).show();
  }

  // Warning Dialog
  static void showWarning(
    BuildContext context,
    String title,
    String description, {
    VoidCallback? onOkPress,
    VoidCallback? onCancelPress,
    String? btnOkText,
    String? btnCancelText,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.warning,
      animType: AnimType.rightSlide,
      title: title,
      desc: description,
      btnOkOnPress: onOkPress ?? () {},
      btnCancelOnPress: onCancelPress,
      btnOkText: btnOkText,
      btnCancelText: btnCancelText,
    ).show();
  }

  // Success Dialog
  static void showSuccess(
    BuildContext context,
    String title,
    String description, {
    VoidCallback? onOkPress,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.success,
      animType: AnimType.rightSlide,
      title: title,
      desc: description,
      btnOkOnPress: onOkPress ?? () {},
    ).show();
  }

  // Error Dialog
  static void showError(
    BuildContext context,
    String title,
    String description, {
    VoidCallback? onOkPress,
  }) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      title: title,
      desc: description,
      btnOkOnPress: onOkPress ?? () {},
    ).show();
  }
}