import 'package:material_ui/material_ui.dart';

import '../../../core/api_constants.dart';

class WeatherIcon extends StatelessWidget {
  const WeatherIcon(
    this.code, {
    super.key,
    required this.size,
    this.description,
  });

  final String code;
  final double size;
  final String? description;

  static final _validCode = RegExp(r'^[0-9]{2}[dn]$');

  @override
  Widget build(BuildContext context) {
    final unavailable = Icon(
      Icons.broken_image_outlined,
      size: size * .65,
      color: const Color(0xFF5E7188),
    );
    return Semantics(
      label: description,
      child: SizedBox.square(
        dimension: size,
        child: _validCode.hasMatch(code)
            ? Image.network(
                ApiConstants.iconUrl(code),
                excludeFromSemantics: true,
                // Вокруг рисунка в PNG OpenWeather есть прозрачные поля.
                frameBuilder: (context, child, frame, _) => frame == null
                    ? const SizedBox.shrink()
                    : Transform.scale(scale: 1.35, child: child),
                errorBuilder: (context, error, stackTrace) => unavailable,
              )
            : unavailable,
      ),
    );
  }
}
