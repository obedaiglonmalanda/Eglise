import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/hymn.dart';
import '../theme/app_theme.dart';

class CantiqueDetailScreen extends StatelessWidget {
  const CantiqueDetailScreen({
    super.key,
    required this.hymn,
  });

  final Hymn hymn;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final isFav = appState.isHymnFavorite(hymn.id);

    return Scaffold(
      appBar: AppBar(
        title: Text('Cantique n°${hymn.number}'),
        actions: [
          IconButton(
            tooltip: 'Réduire le texte',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () =>
                appState.setReadingScale(appState.readingScale - 0.1),
          ),
          IconButton(
            tooltip: 'Agrandir le texte',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () =>
                appState.setReadingScale(appState.readingScale + 0.1),
          ),
          IconButton(
            tooltip: 'Copier les paroles',
            icon: const Icon(Icons.copy_rounded),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: hymn.fullText));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Paroles copiées.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
          ),
          IconButton(
            tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(
              isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: isFav ? const Color(0xFFB54141) : null,
            ),
            onPressed: () => appState.toggleHymnFavorite(hymn.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 36),
        children: [
          Text(
            hymn.title,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppTheme.navyPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${hymn.category} • ${hymn.author}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < hymn.verses.length; i++) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Couplet ${i + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hymn.verses[i],
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16.5 * appState.readingScale,
                        height: 1.65,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (hymn.hasRefrain && i == 0) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: (isDark ? AppTheme.goldSoft : AppTheme.goldAccent)
                      .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: (isDark ? AppTheme.goldSoft : AppTheme.goldAccent)
                        .withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'REFRAIN',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.0,
                        color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      hymn.refrain,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 16.5 * appState.readingScale,
                        height: 1.65,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ],
      ),
    );
  }
}
