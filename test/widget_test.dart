import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:juros_app/main.dart';

void main() {
  testWidgets('JurosApp renders calculator home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: JurosApp()));
    await tester.pumpAndSettle();

    expect(find.text('Calculadora de Juros'), findsOneWidget);
    expect(find.text('R\$ 20.646,55'), findsOneWidget);
  });
}
