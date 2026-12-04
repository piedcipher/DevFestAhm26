/// The four parallel DevFest tracks, shared by the schedule and speakers
/// features so both use the same taxonomy and filter labels.
enum Track { mobile, webCloud, startup, workshop }

extension TrackLabel on Track {
  String get label => switch (this) {
    Track.mobile => 'Mobile',
    Track.webCloud => 'Web / Cloud',
    Track.startup => 'Non-Tech / Startup',
    Track.workshop => 'Workshop',
  };
}

/// Filter label used for keynotes and other events that have no track.
const kOtherFilterLabel = 'Keynotes & breaks';

/// Shared chip filter options for the schedule and speakers screens.
const kTrackFilters = <String>[
  'All',
  'Mobile',
  'Web / Cloud',
  'Non-Tech / Startup',
  'Workshop',
  kOtherFilterLabel,
];
