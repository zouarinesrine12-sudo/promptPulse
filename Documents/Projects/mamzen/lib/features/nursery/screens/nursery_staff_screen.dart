
import 'package:material_ui/material_ui.dart';import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nursery_log_model.dart';
import '../providers/nursery_providers.dart';

class NurseryStaffScreen extends ConsumerWidget {
  final String childId;
  final String staffId;
  final String childName;

  const NurseryStaffScreen({
    super.key,
    required this.childId,
    required this.staffId,
    required this.childName,
  });

  Future<void> _saveActivity(
    BuildContext context,
    WidgetRef ref,
    String type,
    String description,
  ) async {
    try {
      final log = NurseryLogModel(
        id: '',
        childId: childId,
        type: type,
        description: description,
        createdBy: staffId,
        createdAt: DateTime.now(),
      );

      await ref.read(nurseryRepositoryProvider).addLog(log);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Activité enregistrée avec succès !'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de l’enregistrement : $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showIncidentDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Signaler un incident'),
          content: TextField(
            controller: controller,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Décrivez brièvement l’incident...',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                final description = controller.text.trim();

                if (description.isEmpty) return;

                Navigator.pop(dialogContext);

                await _saveActivity(
                  context,
                  ref,
                  NurseryLogModel.incident,
                  description,
                );

                controller.dispose();
              },
              child: const Text('Enregistrer'),
            ),
          ],
        );
      },
    );
  }

  Widget _activityButton({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required IconData icon,
    required Color color,
    required String type,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 85,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          _saveActivity(context, ref, type, '');
        },
        icon: Icon(icon, size: 30),
        label: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Crèche'),
        backgroundColor: Colors.pink.shade100,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Bonjour !',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
'Suivi de $childName',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 25),

            _activityButton(
              context: context,
              ref: ref,
              title: 'A mangé',
              icon: Icons.restaurant,
              color: Colors.orange,
              type: NurseryLogModel.meal,
            ),

            const SizedBox(height: 15),

            _activityButton(
              context: context,
              ref: ref,
              title: 'Dort',
              icon: Icons.bed,
              color: Colors.indigo,
              type: NurseryLogModel.sleep,
            ),

            const SizedBox(height: 15),

            _activityButton(
              context: context,
              ref: ref,
              title: 'Changé',
              icon: Icons.child_care,
              color: Colors.teal,
              type: NurseryLogModel.diaper,
            ),

            const SizedBox(height: 15),

            _activityButton(
              context: context,
              ref: ref,
              title: 'Activité',
              icon: Icons.palette,
              color: Colors.purple,
              type: NurseryLogModel.activity,
            ),

            const SizedBox(height: 15),

            SizedBox(
              height: 85,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _showIncidentDialog(context, ref),
                icon: const Icon(Icons.warning, size: 30),
                label: const Text(
                  'Signaler un incident',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
