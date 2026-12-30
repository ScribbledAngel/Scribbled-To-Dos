import 'package:flutter/material.dart';

const cream = Color(0xFFFFF3DA);
const paper = Color(0xFFFFFDF7);
const ink = Color(0xFF3A2A20);
const teal = Color(0xFF1F7081);
const orange = Color(0xFFF2672E);
const gold = Color(0xFFFFC53D);
const faded = Color(0xFF6E5B4E);

ThemeData pipTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: teal,
    primary: teal,
    secondary: orange,
    surface: cream,
    onSurface: ink,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: cream,
    appBarTheme: const AppBarTheme(
      backgroundColor: cream,
      foregroundColor: ink,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 24,
        fontWeight: FontWeight.w900,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: paper,
      indicatorColor: gold,
      iconTheme: WidgetStateProperty.all(const IconThemeData(color: ink)),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(color: ink, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    ),
    chipTheme: const ChipThemeData(
      labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w700),
      side: BorderSide(color: ink, width: 1.5),
      iconTheme: IconThemeData(color: ink),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: paper,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}

/// A big squishy arcade button.
class ChunkyButton extends StatefulWidget {
  const ChunkyButton(
    this.label, {
    super.key,
    required this.onTap,
    this.color = paper,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final Color color;
  final IconData? icon;

  @override
  State<ChunkyButton> createState() => _ChunkyButtonState();
}

class _ChunkyButtonState extends State<ChunkyButton> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null;
    final fg = widget.color.computeLuminance() > 0.4 ? ink : Colors.white;
    return Semantics(
      button: true,
      enabled: on,
      child: GestureDetector(
        onTapDown: on ? (_) => setState(() => _down = true) : null,
        onTapUp: on ? (_) => setState(() => _down = false) : null,
        onTapCancel: on ? () => setState(() => _down = false) : null,
        onTap: widget.onTap,
        child: Opacity(
          opacity: on ? 1 : 0.45,
          child: Container(
            margin: EdgeInsets.only(top: _down ? 3 : 0, bottom: _down ? 0 : 3),
            constraints: const BoxConstraints(minHeight: 50),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: widget.color,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: ink, width: 2),
              boxShadow: [
                BoxShadow(color: ink, offset: Offset(0, _down ? 1 : 4)),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 20),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    widget.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: fg,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class PaperCard extends StatelessWidget {
  const PaperCard({
    super.key,
    required this.child,
    this.color = paper,
    this.padding = 14,
  });

  final Widget child;
  final Color color;
  final double padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: ink, width: 2),
    ),
    child: child,
  );
}

/// Asks for a line of text. Null if cancelled.
Future<String?> askText(
  BuildContext context,
  String title, {
  String hint = '',
  String ok = 'Save',
  String text = '',
}) async {
  final c = TextEditingController(text: text);
  final r = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: paper,
      title: Text(title),
      content: TextField(
        controller: c,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(hintText: hint),
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, c.text),
          child: Text(ok),
        ),
      ],
    ),
  );
  return r;
}

String clock(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  return '$h:${t.minute.toString().padLeft(2, '0')}${t.hour < 12 ? 'am' : 'pm'}';
}

String countdown(Duration d) {
  if (d.isNegative) return 'Ding!';
  final m = d.inMinutes, s = d.inSeconds % 60;
  return m >= 60
      ? '${m ~/ 60}h ${m % 60}m'
      : '$m:${s.toString().padLeft(2, '0')}';
}
