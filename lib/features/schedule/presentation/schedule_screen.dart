import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/domain/track.dart';
import 'package:devfestahm26/app/widgets/motion.dart';
import 'package:devfestahm26/features/schedule/data/devfest_schedule.dart';
import 'package:devfestahm26/features/schedule/domain/schedule_event.dart';
import 'package:devfestahm26/features/schedule/presentation/widgets/schedule_event_card.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  static final _rooms =
      devfestSchedule
          .map((event) => event.room)
          .whereType<String>()
          .toSet()
          .toList()
        ..sort();

  final _searchController = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';
  String? _selectedRoom;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ScheduleEvent> get _filteredEvents {
    return devfestSchedule.where((event) {
      final matchesFilter =
          _selectedFilter == 'All' || event.filterLabel == _selectedFilter;
      final matchesRoom = _selectedRoom == null || event.room == _selectedRoom;
      final matchesQuery = event.searchableText.contains(_query);
      return matchesFilter && matchesRoom && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final events = _filteredEvents;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        top: false,
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16 + MediaQuery.paddingOf(context).top,
                      20,
                      28 + MediaQuery.paddingOf(context).bottom,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSearchField(),
                        const SizedBox(height: 14),
                        _buildFilters(),
                        const SizedBox(height: 8),
                        _buildRoomFilters(),
                        const SizedBox(height: 24),
                        _buildResultsHeading(events.length),
                        const SizedBox(height: 12),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 240),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            final slide = Tween<Offset>(
                              begin: const Offset(0, 0.025),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: slide,
                                child: child,
                              ),
                            );
                          },
                          child: events.isEmpty
                              ? _buildEmptyState()
                              : Column(
                                  key: ValueKey((
                                    _selectedFilter,
                                    _selectedRoom,
                                    _query,
                                  )),
                                  children: [
                                    for (final (index, event) in events.indexed)
                                      FadeSlideIn(
                                        key: ValueKey(event.id),
                                        index: index,
                                        child: ScheduleEventCard(event: event),
                                      ),
                                  ],
                                ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      key: const ValueKey('schedule-search'),
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search sessions, speakers, rooms...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  _searchController.clear();
                  setState(() => _query = '');
                },
                icon: const Icon(Icons.close_rounded),
              ),
      ),
    );
  }

  Widget _buildFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in kTrackFilters) ...[
            FilterChip(
              key: ValueKey('track-filter-$filter'),
              label: Text(filter),
              selected: _selectedFilter == filter,
              showCheckmark: false,
              onSelected: (_) => setState(() => _selectedFilter = filter),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildRoomFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            key: const ValueKey('room-filter-all'),
            label: const Text('All rooms'),
            selected: _selectedRoom == null,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selectedRoom = null),
          ),
          const SizedBox(width: 8),
          for (final room in _rooms) ...[
            FilterChip(
              key: ValueKey('room-filter-$room'),
              label: Text(room),
              selected: _selectedRoom == room,
              showCheckmark: false,
              onSelected: (_) => setState(() => _selectedRoom = room),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildResultsHeading(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _selectedFilter == 'All' ? 'Full-day agenda' : _selectedFilter,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.appColors.textPrimary,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            '$count ${count == 1 ? 'event' : 'events'}',
            key: ValueKey(count),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      key: const ValueKey('empty-schedule'),
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      decoration: BoxDecoration(
        color: context.appColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: context.appColors.border),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 34,
            color: context.appColors.textMuted,
          ),
          const SizedBox(height: 10),
          Text(
            'No sessions found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another speaker, room or track.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
