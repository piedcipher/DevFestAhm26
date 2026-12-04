import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/features/speakers/domain/speaker.dart';

class SpeakerAvatar extends StatelessWidget {
  const SpeakerAvatar({
    required this.speaker,
    required this.accent,
    required this.radius,
    required this.fontSize,
    super.key,
  });

  final Speaker speaker;
  final Color accent;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'speaker-avatar-${speaker.id}',
      child: Material(type: MaterialType.transparency, child: _avatar(context)),
    );
  }

  Widget _avatar(BuildContext context) {
    final photoAsset = speaker.photoAsset;
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: MediaQuery.highContrastOf(context)
            ? const []
            : [
                BoxShadow(
                  color: accent.withValues(
                    alpha: Theme.of(context).brightness == Brightness.dark
                        ? 0.10
                        : 0.22,
                  ),
                  blurRadius: 12,
                  spreadRadius: 1,
                ),
              ],
      ),
      child: CircleAvatar(
        radius: radius,
        backgroundColor: accent.withValues(alpha: 0.16),
        foregroundImage: photoAsset == null ? null : AssetImage(photoAsset),
        onForegroundImageError: photoAsset == null
            ? null
            : (error, stackTrace) => FlutterError.reportError(
                FlutterErrorDetails(
                  exception: error,
                  stack: stackTrace,
                  library: 'speaker photos',
                  context: ErrorDescription('while loading $photoAsset'),
                ),
              ),
        child: Text(
          speaker.initials,
          style: TextStyle(
            color: accent,
            fontWeight: FontWeight.w800,
            fontSize: fontSize,
          ),
        ),
      ),
    );
  }
}
