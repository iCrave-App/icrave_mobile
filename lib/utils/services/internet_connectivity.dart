import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';

Future<bool> hasInternetConnection() async {
  // First, check the type of network connectivity
  final connectivityResult = await Connectivity().checkConnectivity();

  if (connectivityResult == ConnectivityResult.none) {
    // No network connection
    return false;
  } else {
    // There is a network connection, but it might not have internet access.
    // Attempt to lookup a well-known host.
    try {
      final result = await InternetAddress.lookup('example.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
    } on SocketException catch (_) {
      // Failed lookup indicates no internet connection.
      return false;
    }
  }
  return false;
}
