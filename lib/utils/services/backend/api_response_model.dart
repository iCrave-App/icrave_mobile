class ApiResponse<T> {
  late bool isSuccess;
  late int? statusCode;
  late bool error;
  late String? message = '';
  late T? data;

  ApiResponse({ message, statusCode, this.data, error}) {
    this.isSuccess= statusCode >= 200 && statusCode <= 300 && !error ;
    this.message = message ?? '';
    this.statusCode = statusCode ?? 000;
  }
}


