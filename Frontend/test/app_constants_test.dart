import 'package:classora/core/constants/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('uses the development computer LAN address by default', () {
    expect(
      AppConstants.resolveBaseUrl(),
      'http://10.54.148.249:8000/api',
    );
  });

  test('prefers an explicit override for a physical device or LAN IP', () {
    expect(
      AppConstants.resolveBaseUrl(
        override: 'http://192.168.1.25:8000/api',
      ),
      'http://192.168.1.25:8000/api',
    );
  });
}
