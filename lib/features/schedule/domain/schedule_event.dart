import 'package:devfestahm26/app/domain/track.dart';

enum ScheduleEventKind { session, workshop, keynote, breakEvent }

class ScheduleEvent {
  const ScheduleEvent({
    required this.id,
    required this.title,
    required this.startMinute,
    required this.endMinute,
    required this.kind,
    this.track,
    this.speakers,
    this.room,
  });

  final String id;
  final String title;
  final int startMinute;
  final int endMinute;
  final ScheduleEventKind kind;
  final Track? track;
  final String? speakers;
  final String? room;

  String get filterLabel => track?.label ?? kOtherFilterLabel;

  String get searchableText => [
    title,
    track?.label,
    speakers,
    room,
  ].whereType<String>().join(' ').toLowerCase();
}

String formatScheduleTime(int minuteOfDay) {
  final hour = minuteOfDay ~/ 60;
  final minute = (minuteOfDay % 60).toString().padLeft(2, '0');
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  final period = hour < 12 ? 'AM' : 'PM';

  return '${displayHour.toString().padLeft(2, '0')}:$minute $period';
}
