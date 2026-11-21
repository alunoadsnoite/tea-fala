import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tea_fala/data/repositories/custom_icon_repository.dart';
import 'package:tea_fala/main.dart';

void main() {
  testWidgets('Cria, move e apaga um ícone pelo app', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = CustomIconRepository.instance;

    await tester.pumpWidget(const TeaFalaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Meus ícones'));
    await tester.tap(find.text('Meus ícones'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Novo ícone'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), '🎨');
    await tester.enterText(fields.at(1), 'Quero pintar');
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    final saved = (await repository.getAll()).single;
    expect(saved.label, 'Quero pintar');
    expect(saved.emoji, '🎨');
    expect(saved.isCustom, isTrue);
    expect(saved.categoryId, 'necessidades');

    await tester.tap(find.text('Quero pintar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Emoções').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Salvar'));
    await tester.pumpAndSettle();

    final moved = (await repository.getAll()).single;
    expect(moved.id, saved.id);
    expect(moved.categoryId, 'emocoes');

    await tester.tap(find.text('Quero pintar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Apagar'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(TextButton, 'Apagar'),
      ),
    );
    await tester.pumpAndSettle();
    expect(await repository.getAll(), isEmpty);
  });
}
