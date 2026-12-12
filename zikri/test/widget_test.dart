
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:azkar/main.dart';

void main() {
  testWidgets('تشغيل تطبيق ذِكري', (WidgetTester tester) async {
    // تهيئة تخزين تجريبي للاختبارات بدلاً من تخزين الجهاز الحقيقي.
    SharedPreferences.setMockInitialValues({});

    // تشغيل التطبيق.
    await tester.pumpWidget(const ZikriApp());

    // انتظار تحميل الأذكار من التخزين التجريبي.
    await tester.pumpAndSettle();

    // التأكد من ظهور اسم التطبيق.
    expect(find.text('ذِكري'), findsOneWidget);

    // التأكد من ظهور الأذكار الأربعة.
    expect(find.text('الحمد لله'), findsOneWidget);
    expect(find.text('أستغفر الله'), findsOneWidget);
    expect(find.text('لا إله إلا الله'), findsOneWidget);
    expect(find.text('الله أكبر'), findsOneWidget);
  });
}
