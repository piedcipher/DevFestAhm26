import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/domain/track.dart';
import 'package:devfestahm26/features/schedule/domain/schedule_event.dart';

class ScheduleEventCard extends StatelessWidget {
  const ScheduleEventCard({required this.event, super.key});

  final ScheduleEvent event;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final brightness = Theme.of(context).brightness;
    final accent = switch (event.kind) {
      ScheduleEventKind.keynote => AppTheme.trackAccent(null, brightness),
      ScheduleEventKind.workshop => AppTheme.trackAccent(
        Track.workshop,
        brightness,
      ),
      ScheduleEventKind.breakEvent => AppTheme.breakAccent(brightness),
      ScheduleEventKind.session => AppTheme.trackAccent(
        event.track ?? Track.workshop,
        brightness,
      ),
    };
    final kindLabel = _kindLabel(event.kind);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: context.glassSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
        boxShadow: context.softShadows,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 78,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    formatScheduleTime(event.startMinute),
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    child: Text(
                      'to ${formatScheduleTime(event.endMinute)}',
                      style: TextStyle(
                        color: colors.textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 3,
              height: 20,
              margin: const EdgeInsets.only(right: 13, top: 2),
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 7,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _TypeBadge(label: kindLabel, color: accent),
                      if (event.track != null)
                        Text(
                          event.track!.label,
                          style: TextStyle(
                            color: colors.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.title,
                    style: TextStyle(
                      color: colors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.3,
                    ),
                  ),
                  if (event.speakers case final speakers?) ...[
                    const SizedBox(height: 7),
                    _MetadataRow(
                      icon: Icons.person_outline_rounded,
                      text: speakers,
                    ),
                  ],
                  if (event.room case final room?) ...[
                    const SizedBox(height: 5),
                    _MetadataRow(icon: Icons.location_on_outlined, text: room),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _kindLabel(ScheduleEventKind kind) {
    return switch (kind) {
      ScheduleEventKind.session => 'SESSION',
      ScheduleEventKind.workshop => 'WORKSHOP',
      ScheduleEventKind.keynote => 'KEYNOTE',
      ScheduleEventKind.breakEvent => 'EVENT',
    };
  }
}

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.55,
        ),
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 14, color: colors.textMuted),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: colors.textSecondary,
              fontSize: 11,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
