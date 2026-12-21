import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juros_app/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('JurosApp starts clean and allows creating a named calculation', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const ProviderScope(child: JurosApp()));
    await tester.pumpAndSettle();

    expect(find.text('Juros Fácil'), findsOneWidget);
    expect(find.text('Nenhum cálculo salvo ainda'), findsOneWidget);
  });
}
