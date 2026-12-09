import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/models/issue.dart';
import '../../core/theme/timeline_colors.dart';
import 'models/timeline_role.dart';
import 'state/timeline_controller.dart';
import 'widgets/status_filter_button.dart';
import 'widgets/timeline_background.dart';
import 'widgets/timeline_list.dart';

/// Landlord's Timeline: issues across all of their units, with a status filter
/// and search. Data comes from IssueRepository.listTimelineIssues.
class LandlordTimelineScreen extends ConsumerStatefulWidget {
  const LandlordTimelineScreen({super.key, this.onIssueTap});

  /// Called when a card is tapped.
  final ValueChanged<Issue>? onIssueTap;

  @override
  ConsumerState<LandlordTimelineScreen> createState() =>
      _LandlordTimelineScreenState();
}

class _LandlordTimelineScreenState
    extends ConsumerState<LandlordTimelineScreen> {
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(timelineControllerProvider.notifier).start();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (mounted) {
        ref.read(timelineControllerProvider.notifier).setQuery(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(timelineControllerProvider);
    final controller = ref.read(timelineControllerProvider.notifier);

    return Scaffold(
      backgroundColor: TimelineColors.background,
      body: TimelineBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Activity Timeline',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: TimelineColors.neutral,
                        ),
                      ),
                    ),
                    StatusFilterButton(
                      selected: state.status,
                      onChanged: (v) => controller.setStatus(v),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: TextField(
                  onChanged: _onQueryChanged,
                  decoration: InputDecoration(
                    hintText: 'Search issues',
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: TimelineColors.tertiary,
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: TimelineList(
                  issues: state.issues,
                  role: TimelineRole.landlord,
                  isLoading: state.isLoading,
                  isLoadingMore: state.isLoadingMore,
                  hasMore: state.hasMore,
                  errorMessage: state.errorMessage,
                  onRetry: controller.refresh,
                  onRefresh: controller.refresh,
                  onLoadMore: controller.loadMore,
                  onIssueTap: widget.onIssueTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}