class ApiResponse<T> {
  late bool isSuccess;
  late int? statusCode;
  late bool error;
  late String? message = '';
  late T? data;

  ApiResponse({ message, statusCode, this.data, error}) {
    final code = statusCode ?? 0;
    final hasError = error == true;
    this.isSuccess = code >= 200 && code <= 300 && !hasError;
    this.message = message ?? '';
    this.statusCode = code;
  }
}


