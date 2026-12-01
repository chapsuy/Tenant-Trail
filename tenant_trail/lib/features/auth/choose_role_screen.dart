import 'package:material_ui/material_ui.dart';
import 'auth_screen.dart';
import 'widgets/auth_progress_trail.dart';
import 'landlord_signup_screen.dart';
import 'tenant_signup_screen.dart';

class ChooseRoleScreen extends StatelessWidget {
  const ChooseRoleScreen({super.key});

  static const Color _background = Color(0xFFA9D7BE);
  static const Color _green = Color(0xFF3D7A4F);
  static const Color _darkGreen = Color(0xFF236138);
  static const Color _subtitleColor = Color(0xFF475569);

  void _selectRole(BuildContext context, String role) {
    if (role == 'Landlord') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const LandlordSignupScreen(),
        ),
      );
    } else if (role == 'Tenant') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const TenantSignupScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 44,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBackButton(context),
                      const SizedBox(height: 36),
                      _buildHeading(),
                      const SizedBox(height: 36),
                      _buildRoleCard(
                        context,
                        title: 'Landlord',
                        description: 'Create a unit and invite your tenant',
                        imagePath: 'assets/images/c_role_landlord_icon.png',
                        onTap: () => _selectRole(context, 'Landlord'),
                      ),
                      const SizedBox(height: 16),
                      _buildRoleCard(
                        context,
                        title: 'Tenant',
                        description: 'Join a unit using an invite code',
                        imagePath: 'assets/images/c_role_tenant_icon.png',
                        onTap: () => _selectRole(context, 'Tenant'),
                      ),
                      const Spacer(),
                      const Center(
                        child: AuthProgressTrail(currentStep: 2),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AuthScreen(),
          ),
        );
      },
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
        child: const Icon(
          Icons.chevron_left,
          size: 24,
          color: _green,
        ),
      ),
    );
  }

  Widget _buildHeading() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Choose your role',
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

  Widget _buildRoleCard(
    BuildContext context, {
    required String title,
    required String description,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return Center(
      child: _RoleCard(
        title: title,
        description: description,
        imagePath: imagePath,
        onTap: onTap,
      ),
    );
  }
}

class _RoleCard extends StatefulWidget {
  final String title;
  final String description;
  final String imagePath;
  final VoidCallback onTap;

  const _RoleCard({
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
          width: 326,
          height: 164,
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
