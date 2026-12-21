import 'dart:convert';

import 'package:juros_app/features/interest/domain/models/saved_calculation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CalculationsLocalRepository {
  const CalculationsLocalRepository();

  static const _storageKey = 'juros_facil_saved_calculations_v1';

  Future<List<SavedCalculation>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (item) => SavedCalculation.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveAll(List<SavedCalculation> calculations) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(calculations.map((c) => c.toJson()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}
