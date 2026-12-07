import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/tenant_trail_branding.dart';
import 'widgets/residence_card.dart';
import 'widgets/issue_statistics.dart';

class TenantHomeScreen extends StatelessWidget {
  const TenantHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Placeholder values; replace with real data after backend integration.
    const tenantName = 'Mark';

    return Scaffold(
      backgroundColor: const Color(0xFFDCEFE4),
      body: SafeArea(
        child: SingleChildScrollView(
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
                child: Column(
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
                    const Text(
                      'Hello, $tenantName',
                      style: TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w800,
                        fontSize: 40,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const ResidenceCard(
                      unitName: 'Unit 4B - Main Living Area',
                      address: 'Greenwood Heights, NY',
                    ),
                    const SizedBox(height: 20),
                    const IssueStatistics(
                      resolvedCount: 5,
                      openCount: 1,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
