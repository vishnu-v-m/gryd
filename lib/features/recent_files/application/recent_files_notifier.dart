import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gryd/core/image_engine/image_source_store.dart';
import 'package:gryd/features/recent_files/domain/recent_file_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _recentFilesPrefsKey = 'gryd_recent_files_v1';

/// Maximum number of recently opened image entries persisted locally.
const int maxRecentFiles = 5;

final recentFilesProvider =
    NotifierProvider<RecentFilesNotifier, List<RecentFileEntry>>(
  RecentFilesNotifier.new,
);

/// Manages the persisted list of up to [maxRecentFiles] recently opened images.
class RecentFilesNotifier extends Notifier<List<RecentFileEntry>> {
  @override
  List<RecentFileEntry> build() {
    _loadFromPrefs();
    return const [];
  }

  Future<void> _loadFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentFilesPrefsKey);
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw) as List<dynamic>;
      final entries = decoded
          .whereType<Map<String, dynamic>>()
          .map(RecentFileEntry.fromJson)
          .where((e) => !ImageSourceStore.isWebKey(e.path))
          .take(maxRecentFiles)
          .toList(growable: false);
      state = entries;
    } catch (_) {
      // Corrupt or unavailable preferences safely fall back to an empty list.
    }
  }

  Future<void> _persist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(state.map((e) => e.toJson()).toList());
      await prefs.setString(_recentFilesPrefsKey, encoded);
    } catch (_) {}
  }

  /// Inserts or promotes [entry] to the front of recents, keeping at most
  /// [maxRecentFiles] items. Synthetic Web keys are ignored because browser
  /// blobs do not persist across sessions.
  void addEntry(RecentFileEntry entry) {
    if (kIsWeb || ImageSourceStore.isWebKey(entry.path)) return;
    final updated = <RecentFileEntry>[
      entry,
      ...state.where((e) => e.path != entry.path),
    ].take(maxRecentFiles).toList(growable: false);
    state = updated;
    _persist();
  }

  /// Removes a single item matching [path] from the recents history.
  void removeByPath(String path) {
    final updated =
        state.where((e) => e.path != path).toList(growable: false);
    if (updated.length == state.length) return;
    state = updated;
    _persist();
  }

  /// Clears the entire recents history.
  void clearAll() {
    if (state.isEmpty) return;
    state = const [];
    _persist();
  }
}
