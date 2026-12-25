import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kakilima_core/kakilima_core.dart';
import 'package:kakilima_merchant/app/app.dart';

void main() {
  testWidgets('layar sambutan memakai tema pedagang (teks 18, tombol 72)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tokenStorageProvider.overrideWithValue(MemoryTokenStorage()),
        ],
        child: const MerchantApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('KAKI LIMA Pedagang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);

    final context = tester.element(find.text('Masuk'));
    expect(Theme.of(context).textTheme.bodyMedium?.fontSize, 18);
    expect(tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(64));

    await tester.tap(find.text('Masuk'));
    await tester.pump();
    expect(find.text('Segera hadir'), findsOneWidget);
  });
}
