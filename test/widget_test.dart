import 'package:flutter_test/flutter_test.dart';
import 'package:wazzfly/shared/models/api_response.dart';

void main() {
  group('ApiResponse', () {
    test('parses success envelope', () {
      final res = ApiResponse.fromJson<Map<String, dynamic>>(
        {
          'status': 'success',
          'action': 'login',
          'success': true,
          'statusCode': 200,
          'message': 'OK',
          'data': {'token': 'abc'},
        },
        (raw) => (raw as Map).cast<String, dynamic>(),
      );

      expect(res.success, isTrue);
      expect(res.statusCode, 200);
      expect(res.data?['token'], 'abc');
    });
  });
}
