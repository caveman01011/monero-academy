import 'package:material_ui/material_ui.dart';

/// Hash en police monospace, avec les zéros de tête en orange.
class HashText extends StatelessWidget {
  const HashText(this.hash, {super.key, this.maxLength, this.fontSize = 13});

  final String hash;

  /// Si défini, tronque le hash et ajoute « … ».
  final int? maxLength;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    var text = hash;
    if (maxLength != null && text.length > maxLength!) {
      text = '${text.substring(0, maxLength)}…';
    }
    final zeros = RegExp(r'^0*').firstMatch(text)?.group(0)?.length ?? 0;
    final base = TextStyle(
      fontFamily: 'monospace',
      fontSize: fontSize,
      color: scheme.onSurface,
    );
    return Text.rich(
      TextSpan(
        style: base,
        children: [
          TextSpan(
            text: text.substring(0, zeros),
            style: const TextStyle(
              color: Color(0xFFFF6600),
              fontWeight: FontWeight.bold,
            ),
          ),
          TextSpan(text: text.substring(zeros)),
        ],
      ),
    );
  }
}
