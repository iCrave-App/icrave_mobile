import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:icrave_mobile/utils/services/backend/api_error_handler.dart';

void main() {
  test('normalizes validation message lists into a displayable string', () {
    final exception = DioException(
      requestOptions: RequestOptions(path: '/chat-rooms'),
      response: Response(
        requestOptions: RequestOptions(path: '/chat-rooms'),
        statusCode: 400,
        data: {
          'error': true,
          'message': [
            'avatar should not be empty',
            'roomType must be one of the following values: free, paid',
          ],
        },
      ),
      type: DioExceptionType.badResponse,
    );

    final response =
        ApiErrorHandler().formatToAppropriateErrorResponse(exception);

    expect(
      response?.data['message'],
      'avatar should not be empty\nroomType must be one of the following values: free, paid',
    );
  });
}
