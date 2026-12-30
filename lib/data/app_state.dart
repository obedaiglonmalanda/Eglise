import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_request.dart';
import '../services/tts_service.dart';

class AppState extends ChangeNotifier {
  AppState({
    SharedPreferences? preferences,
    TtsService? ttsService,
  })  : _prefs = preferences,
        tts = ttsService ?? TtsService();

  static const _keyFavSermons = 'fav_sermons';
  static const _keyFavHymns = 'fav_hymns';
  static const _keyFavVerses = 'fav_verses';
  static const _keySermonNotes = 'sermon_notes';
  static const _keyPrayerRequests = 'prayer_requests';
  static const _keyThemeMode = 'theme_mode';
  static const _keyReadingScale = 'reading_scale';
  static const _keyTtsRate = 'tts_rate';

  SharedPreferences? _prefs;
  final TtsService tts;

  Set<String> _favoriteSermonIds = {};
  Set<String> _favoriteHymnIds = {};
  Set<String> _favoriteVerseKeys = {};
  Map<String, String> _sermonNotes = {};
  List<PrayerRequest> _prayerRequests = [];
  ThemeMode _themeMode = ThemeMode.system;
  double _readingScale = 1.0;
  double _ttsRate = 0.48;

  Set<String> get favoriteSermonIds => Set.unmodifiable(_favoriteSermonIds);
  Set<String> get favoriteHymnIds => Set.unmodifiable(_favoriteHymnIds);
  Set<String> get favoriteVerseKeys => Set.unmodifiable(_favoriteVerseKeys);
  List<PrayerRequest> get prayerRequests => List.unmodifiable(_prayerRequests);
  ThemeMode get themeMode => _themeMode;
  double get readingScale => _readingScale;
  double get ttsRate => _ttsRate;

  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
    final prefs = _prefs!;

    _favoriteSermonIds = (prefs.getStringList(_keyFavSermons) ?? []).toSet();
    _favoriteHymnIds = (prefs.getStringList(_keyFavHymns) ?? []).toSet();
    _favoriteVerseKeys = (prefs.getStringList(_keyFavVerses) ?? []).toSet();

    final notesRaw = prefs.getString(_keySermonNotes);
    if (notesRaw != null && notesRaw.isNotEmpty) {
      final decoded = jsonDecode(notesRaw) as Map<String, dynamic>;
      _sermonNotes = decoded.map((k, v) => MapEntry(k, v.toString()));
    }

    final prayersRaw = prefs.getString(_keyPrayerRequests);
    if (prayersRaw != null && prayersRaw.isNotEmpty) {
      final decoded = jsonDecode(prayersRaw) as List<dynamic>;
      _prayerRequests = decoded
          .map((e) => PrayerRequest.fromJson(e as Map<String, dynamic>))
          .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    final savedTheme = prefs.getString(_keyThemeMode);
    _themeMode = switch (savedTheme) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    _readingScale = (prefs.getDouble(_keyReadingScale) ?? 1.0).clamp(0.85, 1.45);
    _ttsRate = (prefs.getDouble(_keyTtsRate) ?? 0.48).clamp(0.30, 0.70);
    await tts.setSpeechRate(_ttsRate);
    notifyListeners();
  }

  bool isSermonFavorite(String id) => _favoriteSermonIds.contains(id);

  Future<void> toggleSermonFavorite(String id) async {
    if (!_favoriteSermonIds.add(id)) {
      _favoriteSermonIds.remove(id);
    }
    notifyListeners();
    await _prefs?.setStringList(_keyFavSermons, _favoriteSermonIds.toList());
  }

  bool isHymnFavorite(String id) => _favoriteHymnIds.contains(id);

  Future<void> toggleHymnFavorite(String id) async {
    if (!_favoriteHymnIds.add(id)) {
      _favoriteHymnIds.remove(id);
    }
    notifyListeners();
    await _prefs?.setStringList(_keyFavHymns, _favoriteHymnIds.toList());
  }

  static String verseKey(String bookId, int chapter, int verse) =>
      '$bookId:$chapter:$verse';

  bool isVerseFavorite(String bookId, int chapter, int verse) =>
      _favoriteVerseKeys.contains(verseKey(bookId, chapter, verse));

  Future<void> toggleVerseFavorite(String bookId, int chapter, int verse) async {
    final key = verseKey(bookId, chapter, verse);
    if (!_favoriteVerseKeys.add(key)) {
      _favoriteVerseKeys.remove(key);
    }
    notifyListeners();
    await _prefs?.setStringList(_keyFavVerses, _favoriteVerseKeys.toList());
  }

  String sermonNoteFor(String sermonId) => _sermonNotes[sermonId] ?? '';

  Future<void> saveSermonNote(String sermonId, String note) async {
    final trimmed = note.trim();
    if (trimmed.isEmpty) {
      _sermonNotes.remove(sermonId);
    } else {
      _sermonNotes[sermonId] = trimmed;
    }
    notifyListeners();
    await _prefs?.setString(_keySermonNotes, jsonEncode(_sermonNotes));
  }

  Future<void> addPrayerRequest({
    required String authorName,
    required String category,
    required String message,
  }) async {
    final request = PrayerRequest(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      authorName: authorName.trim().isEmpty ? 'Anonyme' : authorName.trim(),
      category: category,
      message: message.trim(),
      createdAt: DateTime.now(),
    );
    _prayerRequests = [request, ..._prayerRequests];
    notifyListeners();
    await _savePrayerRequests();
  }

  Future<void> togglePrayerAnswered(String id) async {
    _prayerRequests = _prayerRequests
        .map((r) => r.id == id ? r.copyWith(isAnswered: !r.isAnswered) : r)
        .toList();
    notifyListeners();
    await _savePrayerRequests();
  }

  Future<void> deletePrayerRequest(String id) async {
    _prayerRequests = _prayerRequests.where((r) => r.id != id).toList();
    notifyListeners();
    await _savePrayerRequests();
  }

  Future<void> _savePrayerRequests() async {
    final encoded = jsonEncode(_prayerRequests.map((r) => r.toJson()).toList());
    await _prefs?.setString(_keyPrayerRequests, encoded);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs?.setString(_keyThemeMode, value);
  }

  Future<void> setReadingScale(double scale) async {
    _readingScale = scale.clamp(0.85, 1.45);
    notifyListeners();
    await _prefs?.setDouble(_keyReadingScale, _readingScale);
  }

  Future<void> setTtsRate(double rate) async {
    _ttsRate = rate.clamp(0.30, 0.70);
    await tts.setSpeechRate(_ttsRate);
    notifyListeners();
    await _prefs?.setDouble(_keyTtsRate, _ttsRate);
  }

  @override
  void dispose() {
    tts.dispose();
    super.dispose();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState appState,
    required super.child,
  }) : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope introuvable dans le contexte.');
    return scope!.notifier!;
  }
}
