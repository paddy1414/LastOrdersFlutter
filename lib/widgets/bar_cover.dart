import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../theme.dart';
import 'bar_image.dart';
import 'stars.dart';

IconData placeIcon(PlaceKind kind) => switch (kind) {
  PlaceKind.bar => Icons.local_bar,
  PlaceKind.restaurant => Icons.restaurant,
};

/// A bar's photo with its name and rating over it, as wide as it can be.
class BarCover extends StatelessWidget {
  const BarCover({
    super.key,
    required this.bar,
    required this.rating,
    this.pictureUrl,
    this.distanceLabel = '',
    this.height = 200,
  });

  final Bar bar;
  final Rating rating;

  /// Shown instead of the bar's own, if set.
  final String? pictureUrl;
  final String distanceLabel;

  /// Grows if large text needs more room.
  final double height;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minWidth: double.infinity, minHeight: height),
    child: Stack(
      alignment: Alignment.bottomLeft,
      children: [
        Positioned.fill(
          child: BarImage(
            pictureUrl ?? bar.pictureUrl,
            icon: placeIcon(bar.kind),
          ),
        ),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0.25, 0.65, 1],
                colors: [Colors.transparent, Colors.black54, Colors.black87],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 48, 16, 14),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Colors.white, fontSize: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                Text(
                  bar.name,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (bar.address.isNotEmpty)
                  Text(
                    bar.address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                RatingLabel(rating),
              ],
            ),
          ),
        ),
        if (distanceLabel.isNotEmpty)
          Positioned(top: 12, right: 12, child: Pill(distanceLabel)),
      ],
    ),
  );
}

/// A small gold label.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const ShapeDecoration(color: gold, shape: StadiumBorder()),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Text(
        text,
        style: const TextStyle(
          color: indigo,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}
