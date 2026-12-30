import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../models/bible_passage.dart';
import '../models/church_info.dart';
import '../models/hymn.dart';
import '../models/sermon.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'contact_screen.dart';
import 'giving_screen.dart';
import 'prayers_screen.dart';
import 'settings_screen.dart';

class EgliseScreen extends StatelessWidget {
  const EgliseScreen({
    super.key,
    required this.churchInfo,
    required this.sermons,
    required this.hymns,
    required this.bible,
  });

  final ChurchInfo churchInfo;
  final List<Sermon> sermons;
  final List<Hymn> hymns;
  final BibleDataset bible;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Église & Vie communautaire'),
        actions: [
          IconButton(
            tooltip: 'Paramètres',
            icon: const Icon(Icons.tune_rounded),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          // Carte identité église
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293D) : AppTheme.navyPrimary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  churchInfo.churchName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  churchInfo.subtitle,
                  style: const TextStyle(
                    color: AppTheme.goldSoft,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  churchInfo.mission,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 13.5,
                    height: 1.48,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Résumé des favoris locaux
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
              child: Row(
                children: [
                  _StatItem(
                    label: 'Sermons\nfavoris',
                    value: '${appState.favoriteSermonIds.length}',
                  ),
                  _StatItem(
                    label: 'Cantiques\nfavoris',
                    value: '${appState.favoriteHymnIds.length}',
                  ),
                  _StatItem(
                    label: 'Versets\nfavoris',
                    value: '${appState.favoriteVerseKeys.length}',
                  ),
                  _StatItem(
                    label: 'Sujets de\nprière',
                    value: '${appState.prayerRequests.length}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const SectionHeader(title: 'Services & espaces'),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.favorite_outline_rounded),
                  title: const Text(
                    'Demandes de prière',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Enregistrez vos sujets de prière et suivez les exaucements',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrayersScreen()),
                  ),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.volunteer_activism_outlined),
                  title: const Text(
                    'Dîmes & Offrandes',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Informations de soutien (Mobile Money & caisse locale)',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => GivingScreen(churchInfo: churchInfo),
                    ),
                  ),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text(
                    'Contact & Localisation',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Adresse, téléphone, horaires et plan d\'accès',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ContactScreen(churchInfo: churchInfo),
                    ),
                  ),
                ),
                const Divider(indent: 56),
                ListTile(
                  leading: const Icon(Icons.tune_rounded),
                  title: const Text(
                    'Paramètres & Apparence',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: const Text(
                    'Thème clair/sombre, taille du texte, à propos',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const SectionHeader(title: 'Programme hebdomadaire'),
          const SizedBox(height: 10),
          ...churchInfo.schedule.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            item.day,
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? AppTheme.goldSoft
                                  : AppTheme.goldAccent,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            item.time,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.4,
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          const SectionHeader(title: 'Toutes les annonces'),
          const SizedBox(height: 10),
          ...churchInfo.announcements.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${a.category} • ${a.date}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        a.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        a.body,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.45,
                          color:
                              theme.colorScheme.onSurface.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
