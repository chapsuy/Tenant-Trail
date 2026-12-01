import 'package:material_ui/material_ui.dart';
import '../../core/widgets/tenant_trail_branding.dart';
import 'widgets/auth_progress_trail.dart';

class LandlordSignupScreen extends StatefulWidget {
  const LandlordSignupScreen({super.key});

  @override
  State<LandlordSignupScreen> createState() =>
      _LandlordSignupScreenState();
}

class _LandlordSignupScreenState extends State<LandlordSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController();
  final _unitController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();

  static const Color _background = Color(0xFFA9D7BE);
  static const Color _green = Color(0xFF3D7A4F);
  static const Color _darkGreen = Color(0xFF236138);
  static const Color _subtitleColor = Color(0xFF475569);
  static const Color _textColor = Color(0xFF615E56);
  static const Color _placeholderColor = Color(0xFF707970);
  static const Color _borderColor = Color(0xFFC0C9BE);

  @override
  void dispose() {
    _addressController.dispose();
    _unitController.dispose();
    _nicknameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  // Validate the form before proceeding.
  void _sendInviteCode() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    // Backend integration will be added later.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Unit creation and invite delivery are coming soon.',
        ),
      ),
    );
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
                  minHeight: constraints.maxHeight > 44
                      ? constraints.maxHeight - 44
                      : 0,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBackButton(),
                      const SizedBox(height: 24),

                      const Center(
                        child: TenantTrailBranding(
                          logoSize: 88,
                          showTitle: false,
                          showTagline: false,
                        ),
                      ),

                      const SizedBox(height: 24),
                      _buildHeading(),
                      const SizedBox(height: 24),

                      _buildFormCard(),
                      const SizedBox(height: 16),

                      _buildInfoCard(
                        icon: Icons.verified_user_outlined,
                        title: 'Secure Trail',
                        description:
                            'Unique invite codes help ensure only '
                            'your invited tenant can access this '
                            "unit's shared record.",
                      ),

                      const SizedBox(height: 12),

                      _buildInfoCard(
                        icon: Icons.auto_awesome_outlined,
                        title: 'Instant Setup',
                        description:
                            'Once joined, your tenant can view '
                            'and report issues for this unit.',
                      ),

                      const SizedBox(height: 24),
                      _buildSendInviteButton(),
                      const SizedBox(height: 32),

                      const Spacer(),

                      const Center(
                        child: AuthProgressTrail(currentStep: 3),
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

  // Back button matching the existing authentication screens.
  Widget _buildBackButton() {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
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
          'Create New Unit',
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
          'Create a dedicated space for your tenant '
          'and invite them to join the trail.',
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

  // All four fields are stacked vertically for readability.
  Widget _buildFormCard() {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(32),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: _darkGreen.withValues(alpha: 0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInputField(
                label: 'Property address',
                hint: '123 Serenity Lane',
                controller: _addressController,
                keyboardType: TextInputType.streetAddress,
                suffixIcon: Icons.location_on_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the property address.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildInputField(
                label: 'Unit number',
                hint: 'Apt 4B',
                controller: _unitController,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the unit number.';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              _buildInputField(
                label: 'Nickname (optional)',
                hint: 'The Sunny Loft',
                controller: _nicknameController,
              ),

              const SizedBox(height: 20),

              _buildInputField(
                label: 'Tenant email',
                hint: 'tenant@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                suffixIcon: Icons.email_outlined,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter the tenant email.';
                  }

                  final emailPattern =
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

                  if (!emailPattern.hasMatch(value.trim())) {
                    return 'Please enter a valid email address.';
                  }

                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable text field with the same styling as auth_screen.dart.
  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    TextInputType? keyboardType,
    TextInputAction textInputAction = TextInputAction.next,
    IconData? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w600,
            fontSize: 11,
            letterSpacing: 0.22,
            color: _textColor,
          ),
        ),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          validator: validator,
          style: const TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w400,
            fontSize: 13,
            color: _textColor,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w400,
              fontSize: 13,
              color: _placeholderColor.withValues(alpha: 0.5),
            ),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.3),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            suffixIcon: suffixIcon == null
                ? null
                : Icon(
                    suffixIcon,
                    size: 19,
                    color: _placeholderColor.withValues(alpha: 0.6),
                  ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(48),
              borderSide: BorderSide(
                color: _borderColor.withValues(alpha: 0.4),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(48),
              borderSide: const BorderSide(
                color: _green,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(48),
              borderSide: const BorderSide(
                color: Color(0xFFB3261E),
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(48),
              borderSide: const BorderSide(
                color: Color(0xFFB3261E),
              ),
            ),
            errorStyle: const TextStyle(
              fontFamily: 'Manrope',
              fontSize: 10,
              color: Color(0xFFB3261E),
            ),
            errorMaxLines: 2,
          ),
        ),
      ],
    );
  }

  // Compact horizontal information cards.
  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 350),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.5),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: _green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: Icon(
                icon,
                color: _darkGreen,
                size: 23,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: _darkGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w400,
                      fontSize: 13,
                      height: 1.5,
                      color: _textColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSendInviteButton() {
    return Center(
      child: SizedBox(
        width: double.infinity,
        height: 58,
        child: ElevatedButton(
          onPressed: _sendInviteCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(48),
            ),
          ),
          child: const Text(
            'Send invite code',
            style: TextStyle(
              fontFamily: 'Manrope',
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }
}
