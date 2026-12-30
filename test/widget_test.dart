import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:amour_divin_tabernacle/app.dart';
import 'package:amour_divin_tabernacle/data/app_state.dart';
import 'package:amour_divin_tabernacle/data/local_repository.dart';
import 'package:amour_divin_tabernacle/models/bible_passage.dart';
import 'package:amour_divin_tabernacle/models/church_info.dart';

void main() {
  testWidgets('Loads Amour Divin Tabernacle app with full Bible and official info',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();

    await tester.pumpWidget(
      AmourDivinApp(
        appState: appState,
        repository: const LocalRepository(useIsolate: false),
      ),
    );
    await tester.pumpAndSettle(const Duration(seconds: 2));

    // Accueil screen displays church title and daily meditation card
    expect(find.text('Amour Divin Tabernacle'), findsWidgets);
    expect(find.text('MÉDITATION DU JOUR'), findsOneWidget);
    expect(find.text('Verset du jour'), findsOneWidget);

    // Navigate to Sermons tab
    await tester.tap(find.text('Sermons').last);
    await tester.pumpAndSettle();
    expect(find.text('Sermons & Prédications'), findsOneWidget);

    // Navigate to Cantiques tab
    await tester.tap(find.text('Cantiques').last);
    await tester.pumpAndSettle();
    expect(find.text('Recueil de cantiques'), findsOneWidget);
    expect(find.text('À Toi la gloire'), findsOneWidget);

    // Open a hymn detail screen
    await tester.tap(find.text('À Toi la gloire'));
    await tester.pumpAndSettle();
    expect(find.text('REFRAIN'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to Bible tab (full LSG 1910)
    await tester.tap(find.text('Bible').last);
    await tester.pumpAndSettle();
    expect(find.text('Sainte Bible'), findsOneWidget);
    expect(find.text('LSG 1910 • 66 livres'), findsOneWidget);
    expect(find.text('Jean 1'), findsOneWidget);

    // Navigate to Église tab and open Giving / Contact
    await tester.tap(find.text('Église').last);
    await tester.pumpAndSettle();
    expect(find.text('Église & Vie communautaire'), findsOneWidget);

    await tester.tap(find.text('Dîmes & Offrandes'));
    await tester.pumpAndSettle();
    expect(find.text('0844 281 642'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    final contactTile = find.text('Contact & Localisation');
    await tester.ensureVisible(contactTile);
    await tester.pumpAndSettle();
    await tester.tap(contactTile);
    await tester.pumpAndSettle();
    expect(find.text('Berger Moise Kaka'), findsOneWidget);
    expect(find.text('contact.adt-nsanda@gmail.com'), findsOneWidget);
  });

  test('Bundled LSG 1910 Bible and official church info are complete', () {
    final bibleRaw = File('assets/data/bible_lsg1910.json').readAsStringSync();
    final bible = BibleDataset.fromJson(
      jsonDecode(bibleRaw) as Map<String, dynamic>,
    );
    expect(bible.books.length, 66);
    expect(bible.totalChapters, 1189);
    expect(bible.totalVerses, 31102);

    final churchRaw = File('assets/data/church_info.json').readAsStringSync();
    final church = ChurchInfo.fromJson(
      jsonDecode(churchRaw) as Map<String, dynamic>,
    );
    expect(church.phoneDisplay, '0844 281 642');
    expect(church.email, 'contact.adt-nsanda@gmail.com');
    expect(church.schedule.length, 4);
    expect(
      church.schedule.map((s) => s.day).toList(),
      ['Dimanche', 'Lundi', 'Mercredi', 'Vendredi'],
    );
  });

  test('AppState persists favorites, TTS rate, and prayer requests locally',
      () async {
    SharedPreferences.setMockInitialValues({});
    final appState = AppState();
    await appState.init();

    await appState.toggleSermonFavorite('s1');
    await appState.toggleHymnFavorite('h1');
    await appState.toggleVerseFavorite('jean', 3, 16);
    await appState.saveSermonNote('s1', 'Note importante');
    await appState.addPrayerRequest(
      authorName: 'Frère Jean',
      category: 'Guérison',
      message: 'Prière pour un rétablissement complet.',
    );
    await appState.setThemeMode(ThemeMode.dark);
    await appState.setReadingScale(1.2);
    await appState.setTtsRate(0.6);

    // Reload from SharedPreferences
    final reloaded = AppState();
    await reloaded.init();

    expect(reloaded.isSermonFavorite('s1'), isTrue);
    expect(reloaded.isHymnFavorite('h1'), isTrue);
    expect(reloaded.isVerseFavorite('jean', 3, 16), isTrue);
    expect(reloaded.sermonNoteFor('s1'), 'Note importante');
    expect(reloaded.prayerRequests.length, 1);
    expect(reloaded.prayerRequests.first.authorName, 'Frère Jean');
    expect(reloaded.themeMode, ThemeMode.dark);
    expect(reloaded.readingScale, closeTo(1.2, 0.001));
    expect(reloaded.ttsRate, closeTo(0.6, 0.001));
  });
}
