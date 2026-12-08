import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/models/backend_exception.dart';
import '../../backend/models/invite.dart';
import '../../backend/providers.dart';
import '../../core/widgets/tenant_trail_branding.dart';
import '../shell/landlord_shell.dart';
import 'widgets/auth_progress_trail.dart';

class LandlordSignupScreen extends ConsumerStatefulWidget {
  const LandlordSignupScreen({super.key});

  @override
  ConsumerState<LandlordSignupScreen> createState() =>
      _LandlordSignupScreenState();
}

class _LandlordSignupScreenState extends ConsumerState<LandlordSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController();
  final _unitController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();

  bool _isSubmitting = false;
  String? _errorMessage;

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

  Future<void> _sendInviteCode() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final unitRepo = ref.read(unitRepositoryProvider);
      final inviteRepo = ref.read(inviteRepositoryProvider);

      final unit = await unitRepo.createUnit(
        address: _addressController.text.trim(),
        unitNumber: _unitController.text.trim(),
        nickname: _nicknameController.text.trim().isEmpty
            ? null
            : _nicknameController.text.trim(),
      );

      final invite = await inviteRepo.createInvite(
        unitId: unit.id,
        tenantEmail: _emailController.text.trim(),
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      await _showInviteCodeDialog(invite);
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LandlordShell()),
        (route) => false,
      );
    } on BackendException catch (error) {
      if (!mounted) return;
      setState(() => _errorMessage = error.message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Could not create unit and invite. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Future<void> _showInviteCodeDialog(Invite invite) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        var copied = false;
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: const Color(0xFFF1F7F2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              title: const Text(
                'Unit Created!',
                style: TextStyle(
                  fontFamily: 'Manrope',
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                  color: _darkGreen,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Share this 6-digit invite code with ${invite.tenantEmail}. It expires in 7 days.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: 'Manrope',
                      fontSize: 13,
                      color: _subtitleColor,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _borderColor),
                    ),
                    child: SelectableText(
                      invite.code,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w800,
                        fontSize: 28,
                        letterSpacing: 6,
                        color: _darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: invite.code));
                      setDialogState(() => copied = true);
                    },
                    icon: Icon(
                      copied ? Icons.check : Icons.copy_outlined,
                      size: 18,
                      color: _green,
                    ),
                    label: Text(
                      copied ? 'Copied!' : 'Copy Code',
                      style: const TextStyle(
                        fontFamily: 'Manrope',
                        fontWeight: FontWeight.w700,
                        color: _green,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: _green),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(48),
                      ),
                    ),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(48),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      fontFamily: 'Manrope',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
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
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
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
                        if (_errorMessage != null) ...[
                          const SizedBox(height: 16),
                          Center(
                            child: Text(
                              _errorMessage!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: 'Manrope',
                                fontSize: 12,
                                color: Color(0xFFB3261E),
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 24),
                        _buildSendInviteButton(),
                        const SizedBox(height: 32),
                      ],
                    ),
                    const Center(
                      child: AuthProgressTrail(currentStep: 3),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return GestureDetector(
      onTap: _isSubmitting ? null : () => Navigator.pop(context),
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
          enabled: !_isSubmitting,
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
          onPressed: _isSubmitting ? null : _sendInviteCode,
          style: ElevatedButton.styleFrom(
            backgroundColor: _green,
            foregroundColor: Colors.white,
            disabledBackgroundColor: _green.withValues(alpha: 0.6),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(48),
            ),
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: Colors.white,
                  ),
                )
              : const Text(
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
