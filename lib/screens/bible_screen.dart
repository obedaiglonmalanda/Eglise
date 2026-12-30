import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/bible_passage.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({
    super.key,
    required this.bible,
  });

  final BibleDataset bible;

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  late BibleBook _selectedBook;
  late BibleChapter _selectedChapter;
  bool _favoritesOnly = false;
  bool _showSearchBar = false;

  @override
  void initState() {
    super.initState();
    // Ouvre directement Jean 1 si disponible, sinon le premier livre
    _selectedBook = widget.bible.books.firstWhere(
      (b) => b.id == 'jean',
      orElse: () => widget.bible.books.first,
    );
    _selectedChapter = _selectedBook.chapters.first;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  int get _bookIndex => widget.bible.books.indexOf(_selectedBook);
  int get _chapterIndex => _selectedBook.chapters.indexOf(_selectedChapter);

  bool get _canGoPrev => _chapterIndex > 0 || _bookIndex > 0;
  bool get _canGoNext =>
      _chapterIndex < _selectedBook.chapters.length - 1 ||
      _bookIndex < widget.bible.books.length - 1;

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _goToBookChapter(BibleBook book, BibleChapter chapter) {
    final appState = AppStateScope.of(context);
    if (appState.tts.isChapterMode) {
      appState.tts.stop();
    }
    setState(() {
      _selectedBook = book;
      _selectedChapter = chapter;
      _favoritesOnly = false;
      _showSearchBar = false;
      _searchController.clear();
    });
    _scrollToTop();
  }

  void _goPreviousChapter() {
    if (!_canGoPrev) return;
    if (_chapterIndex > 0) {
      _goToBookChapter(_selectedBook, _selectedBook.chapters[_chapterIndex - 1]);
    } else {
      final prevBook = widget.bible.books[_bookIndex - 1];
      _goToBookChapter(prevBook, prevBook.chapters.last);
    }
  }

  void _goNextChapter() {
    if (!_canGoNext) return;
    if (_chapterIndex < _selectedBook.chapters.length - 1) {
      _goToBookChapter(_selectedBook, _selectedBook.chapters[_chapterIndex + 1]);
    } else {
      final nextBook = widget.bible.books[_bookIndex + 1];
      _goToBookChapter(nextBook, nextBook.chapters.first);
    }
  }

  Future<void> _openBookPicker() async {
    final result = await showModalBottomSheet<(BibleBook, BibleChapter)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _BookChapterPickerSheet(
        books: widget.bible.books,
        currentBook: _selectedBook,
        currentChapter: _selectedChapter,
      ),
    );
    if (result != null) {
      _goToBookChapter(result.$1, result.$2);
    }
  }

  List<_VerseEntry> _searchOrFavorites(AppState appState, String query) {
    final results = <_VerseEntry>[];
    if (_favoritesOnly) {
      for (final book in widget.bible.books) {
        for (final chapter in book.chapters) {
          for (final verse in chapter.verses) {
            if (appState.isVerseFavorite(
              book.id,
              chapter.number,
              verse.number,
            )) {
              results.add(
                _VerseEntry(book: book, chapter: chapter, verse: verse),
              );
            }
          }
        }
      }
      return results;
    }

    if (query.length < 3) return results;

    for (final book in widget.bible.books) {
      final bookNameLower = book.name.toLowerCase();
      for (final chapter in book.chapters) {
        for (final verse in chapter.verses) {
          final textMatch = verse.text.toLowerCase().contains(query);
          final refMatch = '$bookNameLower ${chapter.number}:${verse.number}'
              .contains(query);
          if (textMatch || refMatch) {
            results.add(
              _VerseEntry(book: book, chapter: chapter, verse: verse),
            );
            if (results.length >= 100) return results;
          }
        }
      }
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final isSearchActive = _showSearchBar && query.isNotEmpty;

    final List<_VerseEntry> displayed;
    if (_favoritesOnly || isSearchActive) {
      displayed = _searchOrFavorites(appState, query);
    } else {
      displayed = _selectedChapter.verses
          .map(
            (v) => _VerseEntry(
              book: _selectedBook,
              chapter: _selectedChapter,
              verse: v,
            ),
          )
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sainte Bible'),
            Text(
              'LSG 1910 • ${widget.bible.books.length} livres',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Rechercher dans toute la Bible',
            icon: Icon(
              _showSearchBar ? Icons.search_off_rounded : Icons.search_rounded,
            ),
            onPressed: () {
              setState(() {
                _showSearchBar = !_showSearchBar;
                if (!_showSearchBar) _searchController.clear();
                if (_showSearchBar) _favoritesOnly = false;
              });
            },
          ),
          IconButton(
            tooltip: _favoritesOnly
                ? 'Revenir à la lecture'
                : 'Mes versets favoris',
            icon: Icon(
              _favoritesOnly
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
            ),
            onPressed: () => setState(() {
              _favoritesOnly = !_favoritesOnly;
              if (_favoritesOnly) {
                _showSearchBar = false;
                _searchController.clear();
              }
            }),
          ),
          PopupMenuButton<String>(
            tooltip: 'Options de lecture',
            onSelected: (value) {
              if (value == 'inc') {
                appState.setReadingScale(appState.readingScale + 0.1);
              } else if (value == 'dec') {
                appState.setReadingScale(appState.readingScale - 0.1);
              } else if (value == 'rate_slow') {
                appState.setTtsRate(0.38);
              } else if (value == 'rate_norm') {
                appState.setTtsRate(0.48);
              } else if (value == 'rate_fast') {
                appState.setTtsRate(0.60);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'inc', child: Text('Texte plus grand (A+)')),
              PopupMenuItem(value: 'dec', child: Text('Texte plus petit (A-)')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'rate_slow', child: Text('Voix TTS : lente')),
              PopupMenuItem(value: 'rate_norm', child: Text('Voix TTS : normale')),
              PopupMenuItem(value: 'rate_fast', child: Text('Voix TTS : rapide')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showSearchBar)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Rechercher (min. 3 lettres, ex. « amour », « Jean 3:16 »)...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        )
                      : null,
                ),
              ),
            ),

          if (!_favoritesOnly && !isSearchActive) ...[
            // Barre sélecteur Livre / Chapitre + Précédent / Suivant + Lecture TTS chapitre
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Chapitre précédent',
                    onPressed: _canGoPrev ? _goPreviousChapter : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: _openBookPicker,
                      icon: const Icon(Icons.menu_book_rounded, size: 18),
                      label: Text(
                        '${_selectedBook.name} ${_selectedChapter.number}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Chapitre suivant',
                    onPressed: _canGoNext ? _goNextChapter : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                  const SizedBox(width: 2),
                  ListenableBuilder(
                    listenable: appState.tts,
                    builder: (context, _) {
                      final playingThisChapter = appState.tts.isSpeaking &&
                          appState.tts.isChapterMode &&
                          appState.tts.activeBookId == _selectedBook.id &&
                          appState.tts.activeChapterNumber ==
                              _selectedChapter.number;
                      return IconButton.filled(
                        tooltip: playingThisChapter
                            ? 'Arrêter la lecture audio'
                            : 'Écouter le chapitre (TTS)',
                        style: IconButton.styleFrom(
                          backgroundColor: playingThisChapter
                              ? const Color(0xFFB54141)
                              : (isDark
                                  ? AppTheme.goldSoft
                                  : AppTheme.navyPrimary),
                          foregroundColor: playingThisChapter
                              ? Colors.white
                              : (isDark ? AppTheme.navyDeep : Colors.white),
                        ),
                        onPressed: () {
                          if (playingThisChapter) {
                            appState.tts.stop();
                          } else {
                            appState.tts.playChapter(
                              book: _selectedBook,
                              chapter: _selectedChapter,
                            );
                          }
                        },
                        icon: Icon(
                          playingThisChapter
                              ? Icons.stop_rounded
                              : Icons.headphones_rounded,
                          size: 20,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],

          // Mini lecteur TTS actif
          ListenableBuilder(
            listenable: appState.tts,
            builder: (context, _) {
              final tts = appState.tts;
              if (tts.lastError != null) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFB36A1E).withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.volume_off_rounded,
                        size: 18,
                        color: Color(0xFFB36A1E),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tts.lastError!,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                );
              }
              if (!tts.isSpeaking) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293D) : AppTheme.navyPrimary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.graphic_eq_rounded,
                      color: AppTheme.goldSoft,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tts.isChapterMode
                                ? 'Lecture continue (TTS)'
                                : 'Lecture du verset (TTS)',
                            style: const TextStyle(
                              color: AppTheme.goldSoft,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            tts.activeLabel ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (tts.isChapterMode) ...[
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Verset précédent',
                        icon: const Icon(
                          Icons.skip_previous_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => tts.skipVerse(-1),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Verset suivant',
                        icon: const Icon(
                          Icons.skip_next_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                        onPressed: () => tts.skipVerse(1),
                      ),
                    ],
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Arrêter',
                      icon: const Icon(
                        Icons.stop_circle_rounded,
                        color: AppTheme.goldSoft,
                        size: 22,
                      ),
                      onPressed: () => tts.stop(),
                    ),
                  ],
                ),
              );
            },
          ),

          if (isSearchActive && query.length >= 3)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  displayed.length >= 100
                      ? '100 premiers résultats affichés'
                      : '${displayed.length} verset(s) trouvé(s)',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                  ),
                ),
              ),
            ),

          Expanded(
            child: (isSearchActive && query.length < 3)
                ? const EmptyState(
                    icon: Icons.search_rounded,
                    title: 'Recherche biblique',
                    message:
                        'Saisissez au moins 3 caractères pour rechercher parmi les 31 102 versets de Louis Segond 1910.',
                  )
                : displayed.isEmpty
                    ? EmptyState(
                        icon: Icons.menu_book_outlined,
                        title: _favoritesOnly
                            ? 'Aucun verset favori'
                            : 'Aucun verset trouvé',
                        message: _favoritesOnly
                            ? 'Touchez un verset pour l\'ajouter aux favoris ou utilisez le haut-parleur pour l\'écouter.'
                            : 'Essayez un autre mot-clé.',
                      )
                    : ListenableBuilder(
                        listenable: appState.tts,
                        builder: (context, _) {
                          return ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                            itemCount: displayed.length,
                            itemBuilder: (context, index) {
                              final entry = displayed[index];
                              final isFav = appState.isVerseFavorite(
                                entry.book.id,
                                entry.chapter.number,
                                entry.verse.number,
                              );
                              final isActiveTts = appState.tts.isVerseActive(
                                entry.book.id,
                                entry.chapter.number,
                                entry.verse.number,
                              );
                              final showFullRef = _favoritesOnly || isSearchActive;
                              final label =
                                  '${entry.book.name} ${entry.chapter.number}:${entry.verse.number}';

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Card(
                                  clipBehavior: Clip.antiAlias,
                                  color: isActiveTts
                                      ? (isDark
                                              ? AppTheme.goldSoft
                                              : AppTheme.goldAccent)
                                          .withValues(alpha: 0.14)
                                      : null,
                                  child: InkWell(
                                    onTap: showFullRef
                                        ? () => _goToBookChapter(
                                              entry.book,
                                              entry.chapter,
                                            )
                                        : () => appState.toggleVerseFavorite(
                                              entry.book.id,
                                              entry.chapter.number,
                                              entry.verse.number,
                                            ),
                                    onLongPress: () {
                                      final formatted =
                                          '$label — ${entry.verse.text}';
                                      Clipboard.setData(
                                        ClipboardData(text: formatted),
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Verset copié.'),
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        13,
                                        8,
                                        13,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: (isActiveTts || isFav
                                                      ? (isDark
                                                          ? AppTheme.goldSoft
                                                          : AppTheme.goldAccent)
                                                      : theme.colorScheme.primary)
                                                  .withValues(alpha: 0.15),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              showFullRef
                                                  ? label
                                                  : '${entry.verse.number}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w800,
                                                color: isActiveTts || isFav
                                                    ? (isDark
                                                        ? AppTheme.goldSoft
                                                        : AppTheme.goldAccent)
                                                    : theme.colorScheme.primary,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 11),
                                          Expanded(
                                            child: Text(
                                              entry.verse.text,
                                              style: theme.textTheme.bodyLarge
                                                  ?.copyWith(
                                                fontSize:
                                                    15.5 * appState.readingScale,
                                                height: 1.55,
                                              ),
                                            ),
                                          ),
                                          Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                tooltip: isActiveTts
                                                    ? 'Arrêter la lecture'
                                                    : 'Lire ce verset (TTS)',
                                                icon: Icon(
                                                  isActiveTts
                                                      ? Icons.stop_rounded
                                                      : Icons
                                                          .volume_up_outlined,
                                                  size: 19,
                                                  color: isActiveTts
                                                      ? (isDark
                                                          ? AppTheme.goldSoft
                                                          : AppTheme.goldAccent)
                                                      : theme
                                                          .colorScheme.onSurface
                                                          .withValues(
                                                              alpha: 0.55),
                                                ),
                                                onPressed: () {
                                                  if (isActiveTts) {
                                                    appState.tts.stop();
                                                  } else {
                                                    appState.tts.speakPassage(
                                                      label: label,
                                                      text:
                                                          '$label. ${entry.verse.text}',
                                                      bookId: entry.book.id,
                                                      chapterNumber:
                                                          entry.chapter.number,
                                                      verseNumber:
                                                          entry.verse.number,
                                                    );
                                                  }
                                                },
                                              ),
                                              IconButton(
                                                visualDensity:
                                                    VisualDensity.compact,
                                                tooltip: isFav
                                                    ? 'Retirer des favoris'
                                                    : 'Ajouter aux favoris',
                                                icon: Icon(
                                                  isFav
                                                      ? Icons.bookmark_rounded
                                                      : Icons
                                                          .bookmark_border_rounded,
                                                  size: 19,
                                                  color: isFav
                                                      ? (isDark
                                                          ? AppTheme.goldSoft
                                                          : AppTheme.goldAccent)
                                                      : theme
                                                          .colorScheme.onSurface
                                                          .withValues(
                                                              alpha: 0.38),
                                                ),
                                                onPressed: () =>
                                                    appState.toggleVerseFavorite(
                                                  entry.book.id,
                                                  entry.chapter.number,
                                                  entry.verse.number,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _BookChapterPickerSheet extends StatefulWidget {
  const _BookChapterPickerSheet({
    required this.books,
    required this.currentBook,
    required this.currentChapter,
  });

  final List<BibleBook> books;
  final BibleBook currentBook;
  final BibleChapter currentChapter;

  @override
  State<_BookChapterPickerSheet> createState() =>
      _BookChapterPickerSheetState();
}

class _BookChapterPickerSheetState extends State<_BookChapterPickerSheet> {
  final TextEditingController _filterController = TextEditingController();
  String _selectedTestament = 'Tous';
  BibleBook? _pickedBook;

  @override
  void dispose() {
    _filterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _filterController.text.trim().toLowerCase();

    if (_pickedBook != null) {
      final book = _pickedBook!;
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.72,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => setState(() => _pickedBook = null),
                  ),
                  Expanded(
                    child: Text(
                      '${book.name} — Chapitre',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 5,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.25,
                  ),
                  itemCount: book.chapters.length,
                  itemBuilder: (context, index) {
                    final chapter = book.chapters[index];
                    final isCurrent = book.id == widget.currentBook.id &&
                        chapter.number == widget.currentChapter.number;
                    return isCurrent
                        ? FilledButton(
                            onPressed: () =>
                                Navigator.of(context).pop((book, chapter)),
                            style: FilledButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text('${chapter.number}'),
                          )
                        : OutlinedButton(
                            onPressed: () =>
                                Navigator.of(context).pop((book, chapter)),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text('${chapter.number}'),
                          );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    }

    final books = widget.books.where((b) {
      if (_selectedTestament != 'Tous' && b.testament != _selectedTestament) {
        return false;
      }
      if (query.isEmpty) return true;
      return b.name.toLowerCase().contains(query);
    }).toList();

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choisir un livre (66 livres)',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _filterController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                hintText: 'Filtrer un livre (ex. Psaumes, Matthieu)...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: ['Tous', 'Ancien Testament', 'Nouveau Testament']
                  .map(
                    (label) => ChoiceChip(
                      label: Text(
                        label == 'Ancien Testament'
                            ? 'AT (39)'
                            : label == 'Nouveau Testament'
                                ? 'NT (27)'
                                : 'Tous (66)',
                      ),
                      selected: _selectedTestament == label,
                      onSelected: (_) =>
                          setState(() => _selectedTestament = label),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final book = books[index];
                  final isCurrent = book.id == widget.currentBook.id;
                  return ListTile(
                    dense: true,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    selected: isCurrent,
                    title: Text(
                      book.name,
                      style: TextStyle(
                        fontWeight:
                            isCurrent ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${book.testament} • ${book.chapters.length} ch.',
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => setState(() => _pickedBook = book),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerseEntry {
  const _VerseEntry({
    required this.book,
    required this.chapter,
    required this.verse,
  });

  final BibleBook book;
  final BibleChapter chapter;
  final BibleVerse verse;
}
