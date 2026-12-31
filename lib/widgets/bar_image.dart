import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// A bar's picture filling its space, or an icon when it has none or it won't
/// load.
class BarImage extends StatelessWidget {
  const BarImage(this.url, {super.key});

  final String url;

  static const _fallback = DecoratedBox(
    decoration: BoxDecoration(gradient: indigoGradient),
    // Above the middle, clear of the name on a BarCover.
    child: Align(
      alignment: Alignment(0, -0.6),
      child: Icon(Icons.local_bar, size: 56, color: gold),
    ),
  );

  @override
  Widget build(BuildContext context) => url.isEmpty
      ? _fallback
      : CachedNetworkImage(
          imageUrl: url,
          fit: BoxFit.cover,
          placeholder: (_, _) => _fallback,
          errorWidget: (_, _, _) => _fallback,
        );
}
