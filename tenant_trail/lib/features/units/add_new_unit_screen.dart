import 'package:material_ui/material_ui.dart';

class AddNewUnitScreen extends StatefulWidget {
  const AddNewUnitScreen({super.key});

  @override
  State<AddNewUnitScreen> createState() =>
      _AddNewUnitScreenState();
}

class _AddNewUnitScreenState extends State<AddNewUnitScreen> {
  final _formKey = GlobalKey<FormState>();

  final _addressController = TextEditingController();
  final _unitNumberController = TextEditingController();
  final _nicknameController = TextEditingController();
  final _emailController = TextEditingController();

  static const _brandGreen = Color(0xFF236138);
  static const _mutedText = Color(0xFF615E56);

  @override
  void dispose() {
    _addressController.dispose();
    _unitNumberController.dispose();
    _nicknameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    // Part B: Create the unit and generate an invitation
    // using UnitRepository and InviteRepository.

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Form validated. Backend connection pending.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F1EB),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF9F6),
        foregroundColor: _brandGreen,
        elevation: 0,
        title: const Text(
          'Add New Unit',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 20),
            child: CircleAvatar(
              backgroundColor: Color(0xFFE8F1EC),
              child: Icon(
                Icons.person_outline_rounded,
                color: _brandGreen,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFFE8EEE5),
                Color(0xFFF8F1EB),
              ],
            ),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Add New Unit',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Create a dedicated space for your tenant '
                  'and invite them to join the trail.',
                  style: TextStyle(
                    fontSize: 14,
                    color: _mutedText,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 18),

                // Unit information form
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildField(
                          label: 'PROPERTY ADDRESS',
                          hint: '123 Serenity Lane, Oak Creek',
                          controller: _addressController,
                          icon: Icons.location_on_outlined,
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: _buildField(
                                label: 'UNIT NUMBER',
                                hint: 'Apt 4B',
                                controller: _unitNumberController,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildField(
                                label: 'NICKNAME (OPTIONAL)',
                                hint: 'The Sunny Loft',
                                controller: _nicknameController,
                                requiredField: false,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildField(
                          label: 'TENANT EMAIL',
                          hint: 'tenant@example.com',
                          controller: _emailController,
                          icon: Icons.email_outlined,
                          isEmail: true,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _brandGreen,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text(
                              'Send invite code',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                _buildInfoCard(
                  icon: Icons.verified_user_outlined,
                  title: 'Secure Trail',
                  description:
                      'Unique codes ensure only verified tenants '
                      'can access property details and issue logs.',
                ),

                const SizedBox(height: 12),

                _buildInfoCard(
                  icon: Icons.auto_awesome_outlined,
                  title: 'Instant Setup',
                  description:
                      "Once the code is entered, the tenant's "
                      'dashboard is automatically populated '
                      'with current property data.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required String hint,
    required TextEditingController controller,
    IconData? icon,
    bool requiredField = true,
    bool isEmail = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            color: _mutedText,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: isEmail
              ? TextInputType.emailAddress
              : TextInputType.text,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade400,
            ),
            filled: true,
            fillColor: const Color(0xFFF8F7F4),
            suffixIcon: icon == null
                ? null
                : Icon(icon, size: 18, color: _mutedText),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: _brandGreen,
              ),
            ),
          ),
          validator: (value) {
            final text = value?.trim() ?? '';

            if (requiredField && text.isEmpty) {
              return 'Required';
            }

            if (isEmail &&
                !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(text)) {
              return 'Enter a valid email';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: _brandGreen, size: 22),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              color: _mutedText,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
