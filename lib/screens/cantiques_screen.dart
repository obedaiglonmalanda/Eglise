import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/hymn.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'cantique_detail_screen.dart';

class CantiquesScreen extends StatefulWidget {
  const CantiquesScreen({
    super.key,
    required this.hymns,
  });

  final List<Hymn> hymns;

  @override
  State<CantiquesScreen> createState() => _CantiquesScreenState();
}

class _CantiquesScreenState extends State<CantiquesScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _favoritesOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final query = _searchController.text.trim().toLowerCase();

    final filtered = widget.hymns.where((h) {
      if (_favoritesOnly && !appState.isHymnFavorite(h.id)) return false;
      if (query.isEmpty) return true;
      return h.number.toString() == query ||
          h.title.toLowerCase().contains(query) ||
          h.category.toLowerCase().contains(query) ||
          h.refrain.toLowerCase().contains(query) ||
          h.verses.any((v) => v.toLowerCase().contains(query));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recueil de cantiques'),
        actions: [
          IconButton(
            tooltip: _favoritesOnly
                ? 'Afficher tous les cantiques'
                : 'Afficher les favoris',
            icon: Icon(
              _favoritesOnly ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Numéro, titre ou parole...',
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
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.music_note_outlined,
                    title: _favoritesOnly
                        ? 'Aucun cantique favori'
                        : 'Aucun cantique trouvé',
                    message: _favoritesOnly
                        ? 'Touchez le cœur sur un cantique pour l\'ajouter à votre liste.'
                        : 'Vérifiez l\'orthographe ou le numéro recherché.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final hymn = filtered[index];
                      final isFav = appState.isHymnFavorite(hymn.id);

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => CantiqueDetailScreen(hymn: hymn),
                              ),
                            );
                          },
                          leading: Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: (isDark
                                      ? AppTheme.goldSoft
                                      : AppTheme.navyPrimary)
                                  .withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              '${hymn.number}',
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                                color: isDark
                                    ? AppTheme.goldSoft
                                    : AppTheme.navyPrimary,
                              ),
                            ),
                          ),
                          title: Text(
                            hymn.title,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            '${hymn.category} • ${hymn.verses.length} couplets',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface
                                  .withValues(alpha: 0.65),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: isFav
                                ? 'Retirer des favoris'
                                : 'Ajouter aux favoris',
                            icon: Icon(
                              isFav
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: isFav ? const Color(0xFFB54141) : null,
                            ),
                            onPressed: () => appState.toggleHymnFavorite(hymn.id),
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
