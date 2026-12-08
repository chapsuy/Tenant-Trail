import 'dart:ui' show ImageFilter;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/tenant_trail_branding.dart';
import '../../../backend/models/issue.dart';
import 'tenant_home_provider.dart';
import 'widgets/residence_card.dart';
import 'widgets/issue_statistics.dart';

class TenantHomeScreen extends ConsumerWidget {
  const TenantHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeData = ref.watch(tenantHomeProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFE4),
      body: SafeArea(
        child: RefreshIndicator(
          color: const Color(0xFF236138),
          onRefresh: () async {
            ref.invalidate(tenantHomeProvider);

            try {
              await ref.read(tenantHomeProvider.future);
            } catch (_) {
              // The provider's error state is displayed by the homepage.
            }
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: Container(
                      width: double.infinity,
                      height: 65,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFDF9F5).withValues(alpha: 0.6),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.4),
                          width: 1,
                        ),
                      ),
                      alignment: Alignment.centerLeft,
                      child: const TenantTrailBranding(
                        logoSize: 40,
                        showTagline: false,
                        horizontal: true,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 32,
                  ),
                  child: homeData.when(
                    loading: () => const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 80),
                        child: CircularProgressIndicator(
                          color: Color(0xFF236138),
                        ),
                      ),
                    ),
                    error: (error, stackTrace) => Center(
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            size: 40,
                            color: Color(0xFF973600),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Unable to load your homepage.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          TextButton(
                            onPressed: () {
                              ref.invalidate(tenantHomeProvider);
                            },
                            child: const Text('Try again'),
                          ),
                        ],
                      ),
                    ),
                    data: (data) => _buildHomeContent(data),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHomeContent(TenantHomeData data) {
    final unit = data.unit;
    final nickname = unit?.nickname?.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Welcome back',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w600,
            fontSize: 24,
            letterSpacing: 0.22,
            color: Color(0xFF615E56),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Hello, ${data.tenantName}',
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 40,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 24),

        // Current residence
        if (unit != null)
          ResidenceCard(
            unitName: nickname.isEmpty
                ? 'Unit ${unit.unitNumber}'
                : '${unit.unitNumber} - $nickname',
            address: unit.address,
          )
        else
          _buildEmptyCard(
            icon: Icons.home_outlined,
            message: 'You are not currently assigned to a unit.',
          ),

        const SizedBox(height: 20),

        // Issue statistics
        IssueStatistics(
          resolvedCount: data.resolvedCount,
          openCount: data.openCount,
        ),

        const SizedBox(height: 28),

        // Recent activity
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 22,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 12),

        if (data.recentIssues.isEmpty)
          _buildEmptyCard(
            icon: Icons.history_rounded,
            message: 'No recent activity yet.',
          )
        else
          ...data.recentIssues.map(
            (issue) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildActivityCard(issue),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyCard({required IconData icon, required String message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(icon, size: 32, color: const Color(0xFF236138)),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 13,
              color: Color(0xFF615E56),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(Issue issue) {
    final date = issue.updatedAt.toLocal();
    final dateLabel = '${date.month}/${date.day}/${date.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF236138).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.assignment_outlined,
              color: Color(0xFF236138),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  issue.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${issue.status.label} • $dateLabel',
                  style: const TextStyle(
                    fontFamily: 'Manrope',
                    fontSize: 12,
                    color: Color(0xFF615E56),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
