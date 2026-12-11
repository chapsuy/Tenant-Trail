import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/models/backend_exception.dart';
import '../../backend/models/enums.dart';
import '../../backend/providers.dart';
import '../home/landlord/landlord_home_provider.dart';
import '../home/tenant/tenant_home_provider.dart';
import 'auth_screen.dart';
import 'landlord_signup_screen.dart';
import 'tenant_signup_screen.dart';
import 'widgets/auth_background.dart';
import 'widgets/auth_progress_trail.dart';

class ChooseRoleScreen extends ConsumerStatefulWidget {
  const ChooseRoleScreen({super.key});

  @override
  ConsumerState<ChooseRoleScreen> createState() => _ChooseRoleScreenState();
}

class _ChooseRoleScreenState extends ConsumerState<ChooseRoleScreen> {
  static const Color _background = Color(0xFFA9D7BE);
  static const Color _green = Color(0xFF3D7A4F);
  static const Color _darkGreen = Color(0xFF236138);
  static const Color _subtitleColor = Color(0xFF475569);

  bool _isSaving = false;

  Future<void> _selectRole(UserRole role) async {
    if (_isSaving) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFF1F7F2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          'Continue as ${role.label}?',
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: _darkGreen,
          ),
        ),
        content: const Text(
          'Your account role is permanent and cannot be changed later.',
          style: TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            color: _subtitleColor,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text(
              'Cancel',
              style: TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w600,
                color: _subtitleColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Confirm ${role.label}',
              style: const TextStyle(
                fontFamily: 'Manrope',
                fontWeight: FontWeight.w700,
                color: _green,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await ref.read(authRepositoryProvider).setRole(role);
      if (!mounted) return;
      ref.invalidate(currentUserProfileProvider);
      ref.invalidate(landlordHomeProvider);
      ref.invalidate(tenantHomeProvider);
      final Widget nextScreen = role == UserRole.landlord
          ? const LandlordSignupScreen()
          : const TenantSignupScreen();
      Navigator.push(context, MaterialPageRoute(builder: (_) => nextScreen));
    } on BackendException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save your role. Please try again.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleBack() async {
    if (_isSaving) return;
    await ref.read(authRepositoryProvider).signOut();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: AuthBackground(
        child: SafeArea(
          child: Stack(
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxHeight < 700;
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight - 44,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: _buildBackButton(),
                              ),
                              SizedBox(height: compact ? 24 : 36),
                              _buildHeading(),
                              SizedBox(height: compact ? 24 : 32),
                              _buildRoleCard(
                                title: 'Landlord',
                                description:
                                    'Create a unit and invite your tenant',
                                imagePath:
                                    'assets/images/c_role_landlord_icon.png',
                                onTap: () => _selectRole(UserRole.landlord),
                              ),
                              const SizedBox(height: 16),
                              _buildRoleCard(
                                title: 'Tenant',
                                description: 'Join a unit using an invite code',
                                imagePath:
                                    'assets/images/c_role_tenant_icon.png',
                                onTap: () => _selectRole(UserRole.tenant),
                              ),
                              const SizedBox(height: 24),
                            ],
                          ),
                          const Center(
                            child: AuthProgressTrail(currentStep: 2),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (_isSaving)
                Positioned.fill(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.15),
                    child: const Center(
                      child: CircularProgressIndicator(color: _darkGreen),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: _handleBack,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.6),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: _darkGreen.withValues(alpha: 0.08),
              blurRadius: 12,
            ),
          ],
        ),
        alignment: Alignment.center,
        child: const Icon(Icons.chevron_left, size: 24, color: _green),
      ),
    );
  }

  Widget _buildHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          'Choose your role',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 32,
            height: 1.2,
            color: _darkGreen,
          ),
        ),
        SizedBox(height: 12),
        Text(
          "Select how you'll be using Tenant Trail",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w400,
            fontSize: 18,
            color: _subtitleColor,
          ),
        ),
      ],
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String description,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = constraints.maxWidth.clamp(0.0, 326.0);
        return Center(
          child: _RoleCard(
            width: cardWidth,
            title: title,
            description: description,
            imagePath: imagePath,
            onTap: onTap,
          ),
        );
      },
    );
  }
}

class _RoleCard extends StatefulWidget {
  final double width;
  final String title;
  final String description;
  final String imagePath;
  final VoidCallback onTap;

  const _RoleCard({
    required this.width,
    required this.title,
    required this.description,
    required this.imagePath,
    required this.onTap,
  });

  @override
  State<_RoleCard> createState() => _RoleCardState();
}

class _RoleCardState extends State<_RoleCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 140),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          width: widget.width,
          constraints: const BoxConstraints(minHeight: 164),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF236138).withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFF3D7A4F).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  widget.imagePath,
                  width: 32,
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  color: Color(0xFF236138),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                widget.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w400,
                  fontSize: 11,
                  color: Color(0xFF404941),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
