import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kingdom_quest/core/demo/demo_seed_constants.dart';
import 'package:kingdom_quest/features/family/presentation/providers/family_providers.dart';

/// True si el reino demo está cargado.
final demoLoadedProvider = FutureProvider<bool>((ref) async {
  final ds = ref.watch(appSettingsLocalDataSourceProvider);
  final value = await ds.getValue(DemoSeedConstants.settingsKey);
  return value == '1';
});
