import 'package:activity_tracker/main.dart';
import 'package:activity_tracker/app/data/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('shows login screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ActivityTrackerApp(
        initialBinding: BindingsBuilder(() {
          Get.put<AuthService>(AuthService.testing(), permanent: true);
        }),
      ),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
  });
}
