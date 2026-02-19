import 'package:screen_protector/screen_protector.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  final passwordFocusNode = FocusNode();
  final isSecureModeActive = false.obs;
  final isScreenRecording = false.obs;

  @override
  void onInit() {
    super.onInit();
    passwordFocusNode.addListener(_onPasswordFocusChange);
    _initScreenRecordingListener();
  }

  void _onPasswordFocusChange() {
    if (passwordFocusNode.hasFocus) {
      enableSecureMode();
    } else {
      disableSecureMode();
    }
  }

  void _initScreenRecordingListener() {
    ScreenProtector.addListener(
      () {
        print("Screenshot detected");
      },
      (isRecording) {
        isScreenRecording.value = isRecording;
        _checkRecordingStatus();
      },
    );
    _checkRecordingStatus();
  }

  Future<void> _checkRecordingStatus() async {
    isScreenRecording.value = await ScreenProtector.isRecording();
    if (isScreenRecording.value && passwordFocusNode.hasFocus) {
      enableSecureMode();
    } else if (!passwordFocusNode.hasFocus) {
      disableSecureMode();
    }
  }


  Future<void> enableSecureMode() async {
    try {
      await ScreenProtector.preventScreenshotOn();
      isSecureModeActive.value = true;
      print("Secure mode enabled (screen_protector)");
    } catch (e) {
      print("Error enabling secure mode: $e");
    }
  }

  Future<void> disableSecureMode() async {
    try {
      await ScreenProtector.preventScreenshotOff();
      isSecureModeActive.value = false;
      print("Secure mode disabled (screen_protector)");
    } catch (e) {
      print("Error disabling secure mode: $e");
    }
  }

  void login() {
    Get.snackbar(
      "Login Success",
      "Welcome, ${usernameController.text}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.withOpacity(0.1),
      colorText: Colors.green[800],
    );
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    passwordFocusNode.removeListener(_onPasswordFocusChange);
    passwordFocusNode.dispose();
    ScreenProtector.removeListener();
    disableSecureMode();
    super.onClose();
  }
}
