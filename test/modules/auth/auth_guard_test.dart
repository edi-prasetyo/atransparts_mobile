import 'package:atransparts/routes/app_router.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('profile requires login while home remains public', () {
    expect(AuthGuard.requiresLogin(AppRoutes.profile), isTrue);
    expect(AuthGuard.requiresLogin(AppRoutes.checkout), isTrue);
    expect(AuthGuard.requiresLogin(AppRoutes.home), isFalse);
  });
}
