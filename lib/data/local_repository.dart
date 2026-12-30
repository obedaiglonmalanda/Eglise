import 'dart:convert';

import 'package:flutter/foundation.dart' show Uint8List, compute;
import 'package:flutter/services.dart' show rootBundle;

import '../models/bible_passage.dart';
import '../models/church_info.dart';
import '../models/daily_quote.dart';
import '../models/hymn.dart';
import '../models/sermon.dart';

BibleDataset _parseBibleBytes(Uint8List bytes) {
  final rawJson = utf8.decode(bytes);
  final map = jsonDecode(rawJson) as Map<String, dynamic>;
  return BibleDataset.fromJson(map);
}

class AppBundleData {
  const AppBundleData({
    required this.dailyQuotes,
    required this.sermons,
    required this.hymns,
    required this.bible,
    required this.churchInfo,
  });

  final List<DailyQuote> dailyQuotes;
  final List<Sermon> sermons;
  final List<Hymn> hymns;
  final BibleDataset bible;
  final ChurchInfo churchInfo;

  DailyQuote quoteForDate(DateTime date) {
    final dayOfYear = date.difference(DateTime(date.year, 1, 1)).inDays;
    return dailyQuotes[dayOfYear % dailyQuotes.length];
  }
}

class LocalRepository {
  const LocalRepository({this.useIsolate = true});

  final bool useIsolate;

  Future<AppBundleData> loadAll() async {
    final smallResults = await Future.wait([
      rootBundle.loadString('assets/data/daily_quotes.json'),
      rootBundle.loadString('assets/data/sermons.json'),
      rootBundle.loadString('assets/data/hymns.json'),
      rootBundle.loadString('assets/data/church_info.json'),
    ]);

    final bibleData = await rootBundle.load('assets/data/bible_lsg1910.json');
    final bibleBytes = bibleData.buffer.asUint8List(
      bibleData.offsetInBytes,
      bibleData.lengthInBytes,
    );

    final quotesRaw = jsonDecode(smallResults[0]) as List<dynamic>;
    final sermonsRaw = jsonDecode(smallResults[1]) as List<dynamic>;
    final hymnsRaw = jsonDecode(smallResults[2]) as List<dynamic>;
    final churchRaw = jsonDecode(smallResults[3]) as Map<String, dynamic>;

    // Décode la Bible complète (31 102 versets) sur un isolate secondaire sur l'appareil
    final bible = useIsolate
        ? await compute(_parseBibleBytes, bibleBytes)
        : _parseBibleBytes(bibleBytes);

    return AppBundleData(
      dailyQuotes: quotesRaw
          .map((e) => DailyQuote.fromJson(e as Map<String, dynamic>))
          .toList(),
      sermons: sermonsRaw
          .map((e) => Sermon.fromJson(e as Map<String, dynamic>))
          .toList(),
      hymns: hymnsRaw
          .map((e) => Hymn.fromJson(e as Map<String, dynamic>))
          .toList(),
      bible: bible,
      churchInfo: ChurchInfo.fromJson(churchRaw),
    );
  }
}
