import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/bible_passage.dart';

class TtsService extends ChangeNotifier {
  TtsService();

  FlutterTts? _tts;
  bool _initialized = false;
  bool _isSpeaking = false;
  bool _isChapterMode = false;
  double _speechRate = 0.48;
  String? _activeLabel;
  String? _activeBookId;
  int? _activeChapterNumber;
  int? _activeVerseNumber;
  String? _lastError;

  List<BibleVerse> _playlist = [];
  String _playlistBookName = '';
  int _playlistIndex = -1;
  bool _cancelSequence = false;

  bool get isSpeaking => _isSpeaking;
  bool get isChapterMode => _isChapterMode;
  double get speechRate => _speechRate;
  String? get activeLabel => _activeLabel;
  String? get activeBookId => _activeBookId;
  int? get activeChapterNumber => _activeChapterNumber;
  int? get activeVerseNumber => _activeVerseNumber;
  String? get lastError => _lastError;

  bool isVerseActive(String bookId, int chapterNumber, int verseNumber) {
    return _isSpeaking &&
        _activeBookId == bookId &&
        _activeChapterNumber == chapterNumber &&
        _activeVerseNumber == verseNumber;
  }

  Future<bool> _ensureInitialized() async {
    if (_initialized && _tts != null) return true;
    try {
      final tts = FlutterTts();
      await tts.awaitSpeakCompletion(true);
      try {
        final frAvailable = await tts.isLanguageAvailable('fr-FR');
        if (frAvailable == true || frAvailable == 1) {
          await tts.setLanguage('fr-FR');
        } else {
          await tts.setLanguage('fr');
        }
      } catch (_) {
        // Garde la langue par défaut de l'appareil si non vérifiable
      }
      await tts.setSpeechRate(_speechRate);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);

      tts.setErrorHandler((msg) {
        _lastError = msg.toString();
        _isSpeaking = false;
        _isChapterMode = false;
        notifyListeners();
      });

      _tts = tts;
      _initialized = true;
      _lastError = null;
      return true;
    } catch (e) {
      _lastError =
          'La synthèse vocale (TTS) n\'est pas disponible sur cet appareil.';
      notifyListeners();
      return false;
    }
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate.clamp(0.3, 0.75);
    notifyListeners();
    try {
      await _tts?.setSpeechRate(_speechRate);
    } catch (_) {
      // Ignore si le moteur TTS n'est pas encore initialisé
    }
  }

  Future<void> speakPassage({
    required String label,
    required String text,
    String? bookId,
    int? chapterNumber,
    int? verseNumber,
  }) async {
    await stop();
    final ok = await _ensureInitialized();
    if (!ok) return;

    _cancelSequence = false;
    _isChapterMode = false;
    _isSpeaking = true;
    _activeLabel = label;
    _activeBookId = bookId;
    _activeChapterNumber = chapterNumber;
    _activeVerseNumber = verseNumber;
    _lastError = null;
    notifyListeners();

    try {
      await _tts!.speak(text);
    } catch (e) {
      _lastError = 'Impossible de lire ce passage en audio.';
    } finally {
      if (!_isChapterMode) {
        _isSpeaking = false;
        _activeLabel = null;
        _activeBookId = null;
        _activeChapterNumber = null;
        _activeVerseNumber = null;
        notifyListeners();
      }
    }
  }

  Future<void> playChapter({
    required BibleBook book,
    required BibleChapter chapter,
    int startIndex = 0,
  }) async {
    await stop();
    final ok = await _ensureInitialized();
    if (!ok || chapter.verses.isEmpty) return;

    _playlist = chapter.verses;
    _playlistBookName = book.name;
    _playlistIndex = startIndex.clamp(0, _playlist.length - 1);
    _activeBookId = book.id;
    _activeChapterNumber = chapter.number;
    _isChapterMode = true;
    _isSpeaking = true;
    _cancelSequence = false;
    _lastError = null;
    notifyListeners();

    unawaited(_runPlaylist());
  }

  Future<void> _runPlaylist() async {
    while (!_cancelSequence &&
        _isChapterMode &&
        _playlistIndex >= 0 &&
        _playlistIndex < _playlist.length) {
      final current = _playlist[_playlistIndex];
      final header = _playlistIndex == 0
          ? '$_playlistBookName, chapitre $_activeChapterNumber. '
          : '';
      _activeVerseNumber = current.number;
      _activeLabel =
          '$_playlistBookName $_activeChapterNumber:${current.number}';
      notifyListeners();

      try {
        await _tts!.speak('$header Verset ${current.number}. ${current.text}');
      } catch (e) {
        _lastError = 'Erreur pendant la lecture audio.';
        break;
      }

      if (_cancelSequence) break;
      _playlistIndex++;
    }

    if (!_cancelSequence) {
      _resetPlayback();
    }
  }

  Future<void> skipVerse(int delta) async {
    if (!_isChapterMode || _playlist.isEmpty) return;
    final nextIndex = (_playlistIndex + delta).clamp(0, _playlist.length - 1);
    if (nextIndex == _playlistIndex && _isSpeaking) return;

    final bookId = _activeBookId;
    final chNum = _activeChapterNumber;
    final bookName = _playlistBookName;
    final verses = _playlist;

    await stop();
    if (bookId == null || chNum == null) return;

    _playlist = verses;
    _playlistBookName = bookName;
    _playlistIndex = nextIndex;
    _activeBookId = bookId;
    _activeChapterNumber = chNum;
    _isChapterMode = true;
    _isSpeaking = true;
    _cancelSequence = false;
    notifyListeners();
    unawaited(_runPlaylist());
  }

  Future<void> stop() async {
    _cancelSequence = true;
    try {
      await _tts?.stop();
    } catch (_) {
      // Ignore les erreurs d'arrêt si le moteur n'est pas actif
    }
    _resetPlayback();
  }

  void _resetPlayback() {
    _isSpeaking = false;
    _isChapterMode = false;
    _activeLabel = null;
    _activeBookId = null;
    _activeChapterNumber = null;
    _activeVerseNumber = null;
    _playlist = [];
    _playlistIndex = -1;
    notifyListeners();
  }

  @override
  void dispose() {
    _cancelSequence = true;
    _tts?.stop();
    super.dispose();
  }
}
