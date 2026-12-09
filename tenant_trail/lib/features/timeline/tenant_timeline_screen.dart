import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/models/issue.dart';
import '../../core/theme/timeline_colors.dart';
import 'models/timeline_role.dart';
import 'state/timeline_controller.dart';
import 'widgets/status_filter_button.dart';
import 'widgets/timeline_background.dart';
import 'widgets/timeline_list.dart';

/// Tenant's Timeline: only the issues of the tenant's own unit. The
/// repository already limits the list to that unit.
class TenantTimelineScreen extends ConsumerStatefulWidget {
  const TenantTimelineScreen({super.key, this.onIssueTap});

  /// Called when a card is tapped.
  final ValueChanged<Issue>? onIssueTap;

  @override
  ConsumerState<TenantTimelineScreen> createState() =>
      _TenantTimelineScreenState();
}

class _TenantTimelineScreenState extends ConsumerState<TenantTimelineScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(timelineControllerProvider.notifier).start();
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
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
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
              Expanded(
                child: TimelineList(
                  issues: state.issues,
                  role: TimelineRole.tenant,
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