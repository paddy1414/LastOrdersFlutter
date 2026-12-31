import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../services.dart';
import '../theme.dart';

/// A bar's picture filling its space, or an icon when it has none or it won't
/// load.
class BarImage extends StatelessWidget {
  const BarImage(this.url, {super.key, this.icon = Icons.local_bar});

  final String url;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: const BoxDecoration(gradient: indigoGradient),
      // Above the middle, clear of the name on a BarCover.
      child: Align(
        alignment: const Alignment(0, -0.6),
        child: Icon(icon, size: 56, color: gold),
      ),
    );
    if (url.isEmpty) return fallback;
    return CachedNetworkImage(
      imageUrl: url.startsWith('http')
          ? url
          : '${Services.of(context).api.baseUrl}/$url',
      fit: BoxFit.cover,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}
