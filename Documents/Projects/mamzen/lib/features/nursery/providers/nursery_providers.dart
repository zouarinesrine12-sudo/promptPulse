
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/nursery_repository.dart';
import '../models/nursery_log_model.dart';

// Provider du repository
final nurseryRepositoryProvider = Provider<NurseryRepository>((ref) {
  return NurseryRepository();
});

// Provider des activités d'un enfant
final nurseryLogsProvider =
    StreamProvider.family<List<NurseryLogModel>, String>((ref, childId) {
  final repository = ref.watch(nurseryRepositoryProvider);

  return repository.getLogsForChild(childId);
});
