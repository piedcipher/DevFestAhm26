import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/domain/track.dart';

class SpeakerGdeBadge extends StatelessWidget {
  const SpeakerGdeBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.trackAccent(
      Track.startup,
      Theme.of(context).brightness,
    );
    return Tooltip(
      message: 'Google Developer Expert',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'GDE',
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
