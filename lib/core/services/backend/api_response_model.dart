class ResponseModel<T> {
  late int? statusCode;
  late ErrorModel? error;
  late bool? valid = false;
  late String? message = '';
  late T? data;

  ResponseModel({valid, message, statusCode, this.data, error}) {
    this.valid = valid ?? false;
    this.message = message ?? '';
    this.statusCode = statusCode ?? 000;
    this.error = error ?? ErrorModel();
  }
}

class ErrorModel {
  String? errorCode;
  String? message;

  ErrorModel({this.errorCode, this.message});

  @override
  String toString() {
    return '{errorCode: $errorCode, message: $message}';
  }

  factory ErrorModel.fromJson(dynamic data) {
    return ErrorModel(
      errorCode: data['errorCode'] ?? '',
      message: data['message'] ?? data['description'] ?? '',
    );
  }
}

class GenericResponseModel {
  final dynamic success;

  const GenericResponseModel({this.success});

  factory GenericResponseModel.fromResponse(dynamic res) =>
      GenericResponseModel(success: res!);
}
