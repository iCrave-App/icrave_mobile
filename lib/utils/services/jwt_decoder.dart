import 'dart:convert';

Map<String, dynamic> decodeJwt(String token) {
  final parts = token.split('.');
  if (parts.length != 3) {
    throw Exception('Invalid token');
  }

  final header = _decodeBase64(parts[0]);
  final payload = _decodeBase64(parts[1]);

  // Convert timestamps to DateTime
  final payloadMap = json.decode(payload);
  if (payloadMap['iat'] != null) {
    payloadMap['iat_date'] = DateTime.fromMillisecondsSinceEpoch(payloadMap['iat'] * 1000);
  }
  if (payloadMap['exp'] != null) {
    payloadMap['exp_date'] = DateTime.fromMillisecondsSinceEpoch(payloadMap['exp'] * 1000);
  }

  return {
    'header': json.decode(header),
    'payload': payloadMap,
  };
}

String _decodeBase64(String str) {
  String output = str.replaceAll('-', '+').replaceAll('_', '/');
  switch (output.length % 4) {
    case 0:
      break;
    case 2:
      output += '==';
      break;
    case 3:
      output += '=';
      break;
    default:
      throw Exception('Illegal base64url string');
  }
  return utf8.decode(base64Url.decode(output));
}