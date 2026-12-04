import 'package:material_ui/material_ui.dart';

import 'package:devfestahm26/app/app_theme.dart';
import 'package:devfestahm26/app/domain/track.dart';
import 'package:devfestahm26/app/widgets/motion.dart';
import 'package:devfestahm26/features/speakers/data/devfest_speakers.dart';
import 'package:devfestahm26/features/speakers/domain/speaker.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_card.dart';
import 'package:devfestahm26/features/speakers/presentation/widgets/speaker_detail_page.dart';

class SpeakersScreen extends StatefulWidget {
  const SpeakersScreen({super.key});

  @override
  State<SpeakersScreen> createState() => _SpeakersScreenState();
}

class _SpeakersScreenState extends State<SpeakersScreen> {
  static final _locations =
      devfestSpeakers
          .map((speaker) => speaker.location)
          .whereType<String>()
          .where((location) => location.isNotEmpty)
          .toSet()
          .toList()
        ..sort();

  final _searchController = TextEditingController();
  String _query = '';
  String _selectedFilter = 'All';
  String? _selectedLocation;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Speaker> get _filteredSpeakers {
    return devfestSpeakers.where((speaker) {
      final matchesFilter =
          _selectedFilter == 'All' || speaker.filterLabel == _selectedFilter;
      final matchesLocation =
          _selectedLocation == null || speaker.location == _selectedLocation;
      final matchesQuery = speaker.searchableText.contains(_query);
      return matchesFilter && matchesLocation && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final speakers = _filteredSpeakers;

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
                        _buildLocationFilters(),
                        const SizedBox(height: 24),
                        _buildResultsHeading(speakers.length),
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
                          child: speakers.isEmpty
                              ? _buildEmptyState()
                              : Column(
                                  key: ValueKey((
                                    _selectedFilter,
                                    _selectedLocation,
                                    _query,
                                  )),
                                  children: [
                                    for (final (index, speaker)
                                        in speakers.indexed)
                                      FadeSlideIn(
                                        key: ValueKey(speaker.id),
                                        index: index,
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 10,
                                          ),
                                          child: SpeakerCard(
                                            speaker: speaker,
                                            onTap: () => openSpeakerDetail(
                                              context,
                                              speaker,
                                            ),
                                          ),
                                        ),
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
      key: const ValueKey('speaker-search'),
      controller: _searchController,
      onChanged: (value) => setState(() => _query = value.trim().toLowerCase()),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: 'Search speakers, companies, talks...',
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
              key: ValueKey('speaker-track-filter-$filter'),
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

  Widget _buildLocationFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            key: const ValueKey('speaker-location-filter-all'),
            label: const Text('All locations'),
            selected: _selectedLocation == null,
            showCheckmark: false,
            onSelected: (_) => setState(() => _selectedLocation = null),
          ),
          const SizedBox(width: 8),
          for (final location in _locations) ...[
            FilterChip(
              key: ValueKey('speaker-location-filter-$location'),
              label: Text(location),
              selected: _selectedLocation == location,
              showCheckmark: false,
              onSelected: (_) => setState(() => _selectedLocation = location),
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
            _selectedFilter == 'All' ? 'All speakers' : _selectedFilter,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: context.appColors.textPrimary,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            '$count ${count == 1 ? 'speaker' : 'speakers'}',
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
      key: const ValueKey('empty-speakers'),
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
            'No speakers found',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: context.appColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another name, company, location or track.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
