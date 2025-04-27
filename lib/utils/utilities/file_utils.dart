import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

Future<File> downloadFile(String url, String fileName, String secretKey) async {
  final dir = await getApplicationDocumentsDirectory(); // or external storage
  final path = '${dir.path}/$fileName';
  final file = File(path);
  final secureUrl = url;

  Dio _dio =Dio();

  final response = await _dio.get(
    secureUrl,
    options: Options(
      responseType: ResponseType.bytes,
      headers: {
        "share-secret": secretKey,
        "Accept": "*/*",
      },
    ),);
  await file.writeAsBytes(response.data);
  return file;
}
