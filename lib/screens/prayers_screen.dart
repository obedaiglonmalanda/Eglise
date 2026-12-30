import 'package:material_ui/material_ui.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';

class PrayersScreen extends StatefulWidget {
  const PrayersScreen({super.key});

  @override
  State<PrayersScreen> createState() => _PrayersScreenState();
}

class _PrayersScreenState extends State<PrayersScreen> {
  static const _categories = [
    'Guérison',
    'Famille',
    'Direction spirituelle',
    'Action de grâce',
    'Autre',
  ];

  void _openNewPrayerDialog(BuildContext context) {
    final nameController = TextEditingController();
    final messageController = TextEditingController();
    var selectedCategory = _categories.first;
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nouveau sujet de prière',
                      style: Theme.of(sheetContext)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enregistré localement sur votre téléphone (hors-ligne).',
                      style: Theme.of(sheetContext).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nom (facultatif)',
                        hintText: 'Laissez vide pour « Anonyme »',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(
                        labelText: 'Catégorie',
                      ),
                      items: _categories
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setSheetState(() => selectedCategory = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: messageController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        labelText: 'Sujet de prière',
                        hintText: 'Décrivez votre sujet de prière...',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().length < 4) {
                          return 'Veuillez saisir un sujet de prière.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          final appState = AppStateScope.of(context);
                          await appState.addPrayerRequest(
                            authorName: nameController.text,
                            category: selectedCategory,
                            message: messageController.text,
                          );
                          if (!sheetContext.mounted) return;
                          Navigator.of(sheetContext).pop();
                        },
                        icon: const Icon(Icons.check_rounded),
                        label: const Text('Enregistrer'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final appState = AppStateScope.of(context);
    final prayers = appState.prayerRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes de prière'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewPrayerDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Ajouter'),
      ),
      body: prayers.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_outline_rounded,
              title: 'Aucun sujet enregistré',
              message:
                  'Utilisez le bouton « Ajouter » pour garder vos sujets de prière et suivre les exaucements hors-ligne.',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
              itemCount: prayers.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = prayers[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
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
                                color: (item.isAnswered
                                        ? const Color(0xFF2D7A4D)
                                        : (isDark
                                            ? AppTheme.goldSoft
                                            : AppTheme.navyPrimary))
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item.isAnswered ? 'Exaucée' : item.category,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: item.isAnswered
                                      ? const Color(0xFF2D7A4D)
                                      : (isDark
                                          ? AppTheme.goldSoft
                                          : AppTheme.navyPrimary),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${item.authorName} • ${_formatDate(item.createdAt)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: item.isAnswered
                                  ? 'Marquer en cours'
                                  : 'Marquer comme exaucée',
                              icon: Icon(
                                item.isAnswered
                                    ? Icons.check_circle_rounded
                                    : Icons.check_circle_outline_rounded,
                                color: item.isAnswered
                                    ? const Color(0xFF2D7A4D)
                                    : null,
                              ),
                              onPressed: () =>
                                  appState.togglePrayerAnswered(item.id),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              tooltip: 'Supprimer',
                              icon: const Icon(Icons.delete_outline_rounded),
                              onPressed: () =>
                                  appState.deletePrayerRequest(item.id),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.48,
                            decoration: item.isAnswered
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
