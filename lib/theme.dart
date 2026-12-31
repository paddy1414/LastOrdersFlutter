import 'package:material_ui/material_ui.dart';

/// Keep [indigo] and [gold] in step with
/// `android/app/src/main/res/values/colors.xml`.
const indigo = Color(0xFF1F2A6B);
const gold = Color(0xFFFFC857);

/// Behind white text, on headers and home cards.
const indigoGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [indigo, Color(0xFF3F51B5)],
);

ThemeData appTheme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xFF3F51B5),
    tertiary: const Color(0xFFFF4081),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colors,
    appBarTheme: const AppBarTheme(
      backgroundColor: indigo,
      foregroundColor: Colors.white,
      // Keeps its colour when a list scrolls underneath.
      surfaceTintColor: Colors.transparent,
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white70,
      indicatorColor: gold,
      dividerColor: Colors.transparent,
    ),
    listTileTheme: ListTileThemeData(iconColor: colors.primary),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: const CardThemeData(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
    ),
  );
}
