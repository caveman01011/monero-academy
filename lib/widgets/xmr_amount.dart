import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final _xmrFormat = NumberFormat('#,##0.000000', 'fr_FR');

/// Formate un montant en XMR virtuels : `0,600000 XMR`.
String formatXmr(double amount) => '${_xmrFormat.format(amount)} XMR';

/// Montant XMR avec une icône de pièce.
class XmrAmount extends StatelessWidget {
  const XmrAmount(this.amount, {super.key, this.style});

  final double amount;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = style ?? theme.textTheme.headlineSmall;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.toll,
          color: theme.colorScheme.primary,
          size: (textStyle?.fontSize ?? 24) * 1.1,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            formatXmr(amount),
            style: textStyle?.copyWith(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
