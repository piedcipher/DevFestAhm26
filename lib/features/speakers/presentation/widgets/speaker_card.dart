import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/widgets/motion.dart';
import 'package:devfestahm26/features/speakers/domain/speaker.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_avatar.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_gde_badge.dart';

class SpeakerCard extends StatelessWidget {
  const SpeakerCard({required this.speaker, required this.onTap, super.key});

  final Speaker speaker;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final accent = AppTheme.trackAccent(
      speaker.primaryTrack,
      Theme.of(context).brightness,
    );

    return PressScale(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          boxShadow: context.softShadows,
        ),
        child: Material(
          color: context.glassSurface,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.border),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SpeakerAvatar(
                    speaker: speaker,
                    accent: accent,
                    radius: 30,
                    fontSize: 16,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          speaker.name,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (speaker.isGde) ...[
                          const SizedBox(height: 6),
                          const SpeakerGdeBadge(),
                        ],
                        if (speaker.roleLabel.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            speaker.roleLabel,
                            style: TextStyle(
                              color: colors.textSecondary,
                              fontSize: 12,
                              height: 1.3,
                            ),
                          ),
                        ],
                        if (speaker.location case final location?) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_outlined,
                                size: 13,
                                color: colors.textMuted,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  style: TextStyle(
                                    color: colors.textMuted,
                                    fontSize: 11,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
