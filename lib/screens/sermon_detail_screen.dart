import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/sermon.dart';
import '../theme/app_theme.dart';

class SermonDetailScreen extends StatefulWidget {
  const SermonDetailScreen({
    super.key,
    required this.sermon,
  });

  final Sermon sermon;

  @override
  State<SermonDetailScreen> createState() => _SermonDetailScreenState();
}

class _SermonDetailScreenState extends State<SermonDetailScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _noteInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_noteInitialized) {
      final appState = AppStateScope.of(context);
      _noteController.text = appState.sermonNoteFor(widget.sermon.id);
      _noteInitialized = true;
    }
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final isFav = appState.isSermonFavorite(widget.sermon.id);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du sermon'),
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
            tooltip: isFav ? 'Retirer des favoris' : 'Ajouter aux favoris',
            icon: Icon(
              isFav ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
            onPressed: () => appState.toggleSermonFavorite(widget.sermon.id),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293D) : AppTheme.navyPrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.sermon.category.toUpperCase(),
                  style: const TextStyle(
                    color: AppTheme.goldSoft,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.sermon.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  widget.sermon.speaker,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.sermon.date} • ${widget.sermon.location} • ${widget.sermon.duration}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Zone lecteur audio (prête à être connectée à des MP3 locaux ou distants)
          Card(
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              leading: CircleAvatar(
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.12),
                child: Icon(
                  Icons.headphones_rounded,
                  color: theme.colorScheme.primary,
                ),
              ),
              title: const Text(
                'Audio hors-ligne / streaming',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              subtitle: const Text(
                'Aucun fichier MP3 lié pour le moment. Prêt à recevoir vos audios officiels.',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
          const SizedBox(height: 16),

          if (widget.sermon.scriptureRefs.isNotEmpty) ...[
            Text(
              'Références bibliques',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: widget.sermon.scriptureRefs
                  .map(
                    (ref) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (isDark ? AppTheme.goldSoft : AppTheme.goldAccent)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        ref,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppTheme.goldSoft : AppTheme.goldAccent,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 18),
          ],

          Text(
            'Résumé & notes d\'étude',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.sermon.summary,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 15.5 * appState.readingScale,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Divider(),
                  const SizedBox(height: 14),
                  ...widget.sermon.content.map(
                    (paragraph) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        paragraph,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 14.5 * appState.readingScale,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            widget.sermon.transcriptNote,
                            style: theme.textTheme.bodySmall?.copyWith(
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),
          Text(
            'Mes notes personnelles (hors-ligne)',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            minLines: 4,
            maxLines: 8,
            decoration: const InputDecoration(
              hintText:
                  'Écrivez ici vos notes pendant la prédication ou votre méditation...',
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () async {
                await appState.saveSermonNote(
                  widget.sermon.id,
                  _noteController.text,
                );
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Note enregistrée sur cet appareil.'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined, size: 18),
              label: const Text('Enregistrer la note'),
            ),
          ),
        ],
      ),
    );
  }
}
