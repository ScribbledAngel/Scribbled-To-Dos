import 'dart:math';

import '../model/app_data.dart';

/// Pip's lines, read from assets/pip_lines.json.
class PipVoice {
  PipVoice(this._lines, this._random);

  final Map<String, dynamic> _lines;
  final Random _random;
  final List<String> _recent = [];

  bool has(String key) => _lines.containsKey(key);

  List<String> get handStories =>
      (_lines['hand_stories'] as List? ?? const []).cast<String>();

  /// Picks a line for [key], avoiding ones said lately. [soften] drops one
  /// level of cheek, for when you're tired or have been away.
  String say(
    String key,
    Cheek cheek, {
    Map<String, Object?> vars = const {},
    bool soften = false,
  }) {
    final levels = _lines[key] as Map<String, dynamic>?;
    if (levels == null) return '';
    final level = soften && cheek.index > 0
        ? Cheek.values[cheek.index - 1]
        : cheek;
    final all = (levels[level.name] as List).cast<String>();
    final fresh = all.where((l) => !_recent.contains(l)).toList();
    final from = fresh.isEmpty ? all : fresh;
    final line = from[_random.nextInt(from.length)];
    _recent.add(line);
    if (_recent.length > 40) _recent.removeAt(0);
    return line.replaceAllMapped(
      RegExp(r'\{(\w+)\}'),
      (m) => '${vars[m[1]] ?? ''}',
    );
  }
}
