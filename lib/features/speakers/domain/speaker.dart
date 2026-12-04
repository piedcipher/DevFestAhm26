import 'package:devfestahm26/app/domain/track.dart';

enum SpeakerSessionKind { session, workshop, keynote }

class SpeakerSession {
  const SpeakerSession({
    required this.title,
    required this.timeLabel,
    required this.kind,
    this.track,
    this.room,
  });

  final String title;
  final String timeLabel;
  final SpeakerSessionKind kind;
  final Track? track;
  final String? room;
}

class Speaker {
  const Speaker({
    required this.id,
    required this.name,
    this.title,
    this.company,
    this.location,
    this.photoAsset,
    this.isGde = false,
    required this.bio,
    required this.sessions,
  });

  final String id;
  final String name;
  final String? title;
  final String? company;
  final String? location;
  final String? photoAsset;
  final bool isGde;
  final String bio;
  final List<SpeakerSession> sessions;

  String get roleLabel => [title, company].whereType<String>().join(' · ');

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  Track? get primaryTrack => sessions.isEmpty ? null : sessions.first.track;

  String get filterLabel => primaryTrack?.label ?? kOtherFilterLabel;

  String get searchableText => [
    name,
    title,
    company,
    location,
    for (final session in sessions) session.title,
  ].whereType<String>().join(' ').toLowerCase();
}
