import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_darwin/local_auth_darwin.dart';

class BiometricService {
  final LocalAuthentication auth = LocalAuthentication();

  static const iosStrings = IOSAuthMessages(
      cancelButton: 'cancel',
      goToSettingsButton: 'settings',
      goToSettingsDescription: 'Please set up your Touch ID.',
      lockOut: 'Please reenable your Touch ID');

  static const androidStrings = AndroidAuthMessages(
    cancelButton: 'CANCEL',
    goToSettingsButton: 'SETTINGS',
    goToSettingsDescription: 'Please enable your fingerprint.',
    biometricSuccess: 'Authentication successful.',
  );

  Future<bool> checkBiometrics() async {
    bool canCheckBiometrics = false;

    try {
      canCheckBiometrics = await auth.canCheckBiometrics;
    } on PlatformException catch (e) {
      debugPrint("Error checking biometrics: ${e.message}");
    }

    return canCheckBiometrics;
  }

  Future<List<BiometricType>> getAvailableBiometrics() async {
    List<BiometricType> availableBiometrics = [];
    try {
      availableBiometrics = await auth.getAvailableBiometrics();
    } on PlatformException catch (e) {
      debugPrint("Error getting biometrics: ${e.message}");
    }

    return availableBiometrics;
  }

  Future<bool> hasBiometrics() async {
    try {
      bool canCheckBio = await auth.canCheckBiometrics;

      if (canCheckBio == true) {
        List<BiometricType> availableBiometrics = await auth.getAvailableBiometrics();

        if (Platform.isAndroid || Platform.isIOS) {
          if (availableBiometrics.contains(BiometricType.face) ||
              availableBiometrics.contains(BiometricType.fingerprint) ||
              availableBiometrics.contains(BiometricType.iris)) {
            return true;
          } else {
            return false;
          }
        } else {
          return false;
        }
      } else {
        return false;
      }
    } on PlatformException {
      return false;
    }
  }

  Future<bool> authenticate() async {
    bool authenticated = false;

    try {
      authenticated = await auth.authenticate(
        authMessages: const <AuthMessages>[
          androidStrings,
          iosStrings,
        ],
        localizedReason: 'Scan your fingerprint to authenticate',
        options: AuthenticationOptions(useErrorDialogs: true, stickyAuth: true, biometricOnly: Platform.isIOS ? true : false),
      );
    } on PlatformException catch (e) {
      debugPrint("Error using biometric auth: ${e.message}");
      _cancelAuthentication();
    }

    return authenticated;
  }

  void _cancelAuthentication() {
    auth.stopAuthentication();
  }
}
