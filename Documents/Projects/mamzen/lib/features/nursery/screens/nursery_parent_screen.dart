
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nursery_log_model.dart';
import '../providers/nursery_providers.dart';

class NurseryParentScreen extends ConsumerWidget {
  final String childId;
  final String childName;

  const NurseryParentScreen({
    super.key,
    required this.childId,
    required this.childName,
  });

  String _getActivityName(String type) {
    switch (type) {
      case NurseryLogModel.meal:
        return 'A mangé';
      case NurseryLogModel.sleep:
        return 'Dort';
      case NurseryLogModel.diaper:
        return 'Changé';
      case NurseryLogModel.activity:
        return 'Activité';
      case NurseryLogModel.incident:
        return 'Incident';
      default:
        return 'Autre activité';
    }
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case NurseryLogModel.meal:
        return Icons.restaurant;
      case NurseryLogModel.sleep:
        return Icons.bed;
      case NurseryLogModel.diaper:
        return Icons.child_care;
      case NurseryLogModel.activity:
        return Icons.palette;
      case NurseryLogModel.incident:
        return Icons.warning;
      default:
        return Icons.event;
    }
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case NurseryLogModel.meal:
        return Colors.orange;
      case NurseryLogModel.sleep:
        return Colors.indigo;
      case NurseryLogModel.diaper:
        return Colors.teal;
      case NurseryLogModel.activity:
        return Colors.purple;
      case NurseryLogModel.incident:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final year = date.year.toString();
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/$year à $hour:$minute';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logsAsync = ref.watch(nurseryLogsProvider(childId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Suivi de mon enfant'),
        backgroundColor: Colors.pink.shade100,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bonjour !',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Voici les dernières nouvelles de $childName.',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),

            Expanded(
              child: logsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(),
                ),

                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 45,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Impossible de charger les activités.',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(
                            nurseryLogsProvider(childId),
                          );
                        },
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                ),

                data: (logs) {
                  if (logs.isEmpty) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.child_friendly,
                            size: 60,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Aucune activité enregistrée pour le moment.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      final color = _getActivityColor(log.type);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          leading: CircleAvatar(
                            backgroundColor: color.withValues(alpha: 0.15),
                            child: Icon(
                              _getActivityIcon(log.type),
                              color: color,
                            ),
                          ),
                          title: Text(
                            _getActivityName(log.type),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (log.description.isNotEmpty) ...[
                                const SizedBox(height: 5),
                                Text(log.description),
                              ],
                              const SizedBox(height: 6),
                              Text(
                                _formatDate(log.createdAt),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
