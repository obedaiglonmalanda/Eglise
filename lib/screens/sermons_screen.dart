import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/sermon.dart';
import '../widgets/empty_state.dart';
import 'sermon_detail_screen.dart';

class SermonsScreen extends StatefulWidget {
  const SermonsScreen({
    super.key,
    required this.sermons,
  });

  final List<Sermon> sermons;

  @override
  State<SermonsScreen> createState() => _SermonsScreenState();
}

class _SermonsScreenState extends State<SermonsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Tous';
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _categories {
    final cats = widget.sermons.map((s) => s.category).toSet().toList()..sort();
    return ['Tous', ...cats];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appState = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = widget.sermons.where((s) {
      if (_favoritesOnly && !appState.isSermonFavorite(s.id)) return false;
      if (_selectedCategory != 'Tous' && s.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return s.title.toLowerCase().contains(query) ||
          s.speaker.toLowerCase().contains(query) ||
          s.summary.toLowerCase().contains(query) ||
          s.category.toLowerCase().contains(query) ||
          s.date.toLowerCase().contains(query);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sermons & Prédications'),
        actions: [
          IconButton(
            tooltip: _favoritesOnly
                ? 'Afficher tous les sermons'
                : 'Afficher les favoris',
            icon: Icon(
              _favoritesOnly ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Rechercher un titre, thème ou orateur...',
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
          SizedBox(
            height: 40,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                final selected = category == _selectedCategory;
                return ChoiceChip(
                  label: Text(category),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.library_books_outlined,
                    title: _favoritesOnly
                        ? 'Aucun sermon en favori'
                        : 'Aucun résultat',
                    message: _favoritesOnly
                        ? 'Ajoutez des prédications à vos favoris pour les retrouver facilement hors-ligne.'
                        : 'Essayez un autre mot-clé ou réinitialisez le filtre.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 2, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final sermon = filtered[index];
                      final isFav = appState.isSermonFavorite(sermon.id);
                      final hasNote = appState.sermonNoteFor(sermon.id).isNotEmpty;

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SermonDetailScreen(sermon: sermon),
                              ),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primary
                                            .withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        sermon.category,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      sermon.duration,
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.62),
                                      ),
                                    ),
                                    const Spacer(),
                                    if (hasNote)
                                      Padding(
                                        padding: const EdgeInsets.only(right: 4),
                                        child: Icon(
                                          Icons.edit_note_rounded,
                                          size: 20,
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      tooltip: isFav
                                          ? 'Retirer des favoris'
                                          : 'Ajouter aux favoris',
                                      icon: Icon(
                                        isFav
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_border_rounded,
                                        color: isFav
                                            ? theme.colorScheme.primary
                                            : null,
                                      ),
                                      onPressed: () =>
                                          appState.toggleSermonFavorite(sermon.id),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  sermon.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${sermon.speaker} • ${sermon.date} • ${sermon.location}',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.66),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  sermon.summary,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurface
                                        .withValues(alpha: 0.8),
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
