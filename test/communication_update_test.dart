import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tea_fala/core/language/language_service.dart';
import 'package:tea_fala/core/theme/communication_speech.dart';
import 'package:tea_fala/core/language/translation_service.dart';
import 'package:tea_fala/data/repositories/communication_repository.dart';
import 'package:tea_fala/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Os seis áudios essenciais estão no pacote', () async {
    expect(essentialPortugueseAudio, hasLength(6));
    for (final path in essentialPortugueseAudio.values) {
      final audio = await rootBundle.load('assets/$path');
      expect(audio.lengthInBytes, greaterThan(44));
      expect(audio.getUint32(0), 0x52494646); // RIFF
      expect(audio.getUint32(8), 0x57415645); // WAVE
    }
  });

  testWidgets('Cartões mantêm rótulos acessíveis e falam no modo só imagens', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final spoken = <String>[];
    const ttsChannel = MethodChannel('flutter_tts');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(ttsChannel, (
      call,
    ) async {
      if (call.method == 'speak') {
        spoken.add(call.arguments as String);
      }
      return 1;
    });
    addTearDown(() {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        ttsChannel,
        null,
      );
    });

    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(const TeaFalaApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Meus ícones'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Switch))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Necessidades'));
    await tester.pumpAndSettle();

    final card = find.descendant(
      of: find.byType(GridView),
      matching: find.bySemanticsLabel('Quero silêncio'),
    );
    await tester.scrollUntilVisible(card.hitTestable(), 150);
    expect(find.text('Quero silêncio'), findsNothing);
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(spoken, ['Quero silêncio']);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Ler a frase'));
    await tester.pumpAndSettle();
    expect(spoken, ['Quero silêncio', 'Quero silêncio']);

    await tester.tap(find.text('Mostrar frase'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(SelectableText, 'Quero silêncio'), findsOneWidget);
    Navigator.of(tester.element(find.byType(AlertDialog))).pop();
    await tester.pumpAndSettle();

    // A long phrase must leave space to keep using the cards on a short screen.
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 320);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
    final grid = find.byType(GridView);
    final gridScroll = find.descendant(
      of: grid,
      matching: find.byType(Scrollable),
    );
    tester.state<ScrollableState>(gridScroll).position.jumpTo(0);
    await tester.pumpAndSettle();
    final firstCard = find.descendant(
      of: grid,
      matching: find.bySemanticsLabel('Tenho fome'),
    );
    for (var i = 0; i < 18; i++) {
      expect(firstCard.hitTestable(), findsOneWidget);
      await tester.tap(firstCard.hitTestable());
      await tester.pumpAndSettle();
    }
    expect(spoken, hasLength(20));
    expect(tester.takeException(), isNull);

    semantics.dispose();
  });

  test(
    'Catálogo inclui traduções para todos os cartões em cada idioma',
    () async {
      final repo = CommunicationRepository.instance;
      final language = LanguageService.instance;
      final translation = TranslationService(language);
      final ids = <String>{};
      for (final category in repo.categories) {
        final cards = repo.itemsByCategory(category.id);
        expect(cards.length, greaterThanOrEqualTo(10));
        for (final card in cards) {
          expect(ids.add(card.id), isTrue);
          for (final locale in AppLanguage.values) {
            await language.setLanguage(locale);
            expect(translation.t(card.id), isNot(card.id));
          }
        }
      }
      expect(ids, hasLength(56));
      await language.setLanguage(AppLanguage.pt);
    },
  );
}
