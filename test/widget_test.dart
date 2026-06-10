import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mela_fi/main.dart';

void main() {
  testWidgets('MelaFi app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: MelaFiApp()));
    await tester.pump();
  });
}
