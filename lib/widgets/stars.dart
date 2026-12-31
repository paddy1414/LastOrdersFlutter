import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';

/// A read-only average, rounded to the nearest half star. For dark backgrounds.
class RatingLabel extends StatelessWidget {
  const RatingLabel(this.rating, {super.key});

  final Rating rating;

  @override
  Widget build(BuildContext context) {
    final average = rating.average;
    if (average == null) return const Text('No ratings yet');
    final halves = (average * 2).round();
    return Semantics(
      label: '${average.toStringAsFixed(1)} out of 5, ${rating.count} ratings',
      excludeSemantics: true,
      // Wraps rather than overflowing on narrow screens or with large text.
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (var star = 1; star <= 5; star++)
            Icon(
              halves >= star * 2
                  ? Icons.star
                  : halves == star * 2 - 1
                  ? Icons.star_half
                  : Icons.star_border,
              size: 18,
              color: gold,
            ),
          const SizedBox(width: 4),
          Text('${average.toStringAsFixed(1)} (${rating.count})'),
        ],
      ),
    );
  }
}

/// Five tappable stars. A null [onChanged] disables them.
class StarInput extends StatelessWidget {
  const StarInput({super.key, required this.value, required this.onChanged});

  final int value;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var star = 1; star <= 5; star++)
        IconButton(
          tooltip: star == 1 ? '1 star' : '$star stars',
          color: Colors.amber.shade700,
          onPressed: onChanged == null ? null : () => onChanged!(star),
          icon: Icon(star <= value ? Icons.star : Icons.star_border),
        ),
    ],
  );
}
