import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const HassansLearningApp());
}

class HassansLearningApp extends StatelessWidget {
  const HassansLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    const forest = Color(0xFF245B4A);
    return MaterialApp(
      title: "Hassan's Learning",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          surface: const Color(0xFFF7F8F5),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F5),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE3DD)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFDCE3DD)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: forest, width: 1.5),
          ),
        ),
      ),
      home: const RegistrationPage(),
    );
  }
}

class RegistrationPage extends StatefulWidget {
  const RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage> {
  static const _institutions = [
    "Hassan's Learning Academy",
    'Northstar University',
    'Lakeside Institute',
    'Meridian College',
    'Other institution',
  ];

  static const _memberships = [
    'Learning updates',
    'Career community',
    'Mentor circle',
  ];

  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _institution;
  bool _hidePassword = true;
  bool _hideConfirmPassword = true;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final fullName =
        '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}';
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(
          Icons.check_circle_outline,
          color: Color(0xFF245B4A),
          size: 44,
        ),
        title: const Text('You’re on your way'),
        content: Text(
          "Thanks, $fullName. Your Hassan's Learning registration is ready for "
          '${_institution ?? 'your institution'}.\n\n'
          'This demo keeps your details on this device and does not send them '
          'to a server.',
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 680;
            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isWide ? 32 : 20,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBrand(),
                      const SizedBox(height: 26),
                      _buildFormCard(isWide),
                      const SizedBox(height: 22),
                      const Text(
                        "By creating an account, you agree to Hassan's "
                        'Learning community guidelines.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF748078),
                          fontSize: 12,
                          height: 1.5,
                        ),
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

  Widget _buildBrand() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF245B4A),
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                color: Colors.white,
                size: 23,
              ),
            ),
            const SizedBox(width: 11),
            const Text(
              "Hassan's",
              style: TextStyle(
                color: Color(0xFF183D32),
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(width: 6),
            const Text(
              'LEARNING',
              style: TextStyle(
                color: Color(0xFF718078),
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Your next chapter\nstarts here.',
          style: TextStyle(
            color: Color(0xFF183D32),
            fontSize: 34,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Create your learner profile and find a community that helps you grow.',
          style: TextStyle(color: Color(0xFF65736B), height: 1.5, fontSize: 15),
        ),
      ],
    );
  }

  Widget _buildFormCard(bool isWide) {
    return Container(
      padding: EdgeInsets.all(isWide ? 28 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6EBE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C173C30),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create your account',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1E382E),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'A few details are all we need to get started.',
              style: TextStyle(color: Color(0xFF718078), fontSize: 13),
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Personal details',
              'Tell us a little about yourself',
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _textField(
                keyName: 'first-name',
                label: 'First name',
                controller: _firstNameController,
                capitalization: TextCapitalization.words,
                validator: _validateName,
                autofillHint: AutofillHints.givenName,
              ),
              _textField(
                keyName: 'last-name',
                label: 'Last name',
                controller: _lastNameController,
                capitalization: TextCapitalization.words,
                validator: _validateName,
                autofillHint: AutofillHints.familyName,
              ),
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _textField(
                keyName: 'email',
                label: 'Email address',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                capitalization: TextCapitalization.none,
                validator: _validateEmail,
                autofillHint: AutofillHints.email,
              ),
              _textField(
                keyName: 'phone',
                label: 'Phone number',
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                capitalization: TextCapitalization.none,
                validator: _validatePhone,
                autofillHint: AutofillHints.telephoneNumber,
              ),
            ),
            const SizedBox(height: 14),
            _textField(
              keyName: 'address',
              label: 'Address',
              controller: _addressController,
              capitalization: TextCapitalization.words,
              validator: _validateAddress,
              autofillHint: AutofillHints.fullStreetAddress,
            ),
            const SizedBox(height: 24),
            _sectionTitle(
              'Learning profile',
              'Help us tailor your learning experience',
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              key: const ValueKey('institution'),
              initialValue: _institution,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Institution',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
              hint: const Text('Choose your institution'),
              items: _institutions
                  .map(
                    (institution) => DropdownMenuItem(
                      value: institution,
                      child: Text(institution),
                    ),
                  )
                  .toList(),
              validator: (value) =>
                  value == null ? 'Select an institution' : null,
              onChanged: (value) => setState(() => _institution = value),
            ),
            const SizedBox(height: 20),
            _radioField(
              keyName: 'gender',
              label: 'Gender',
              options: const [
                'Woman',
                'Man',
                'Non-binary',
                'Prefer not to say',
              ],
            ),
            const SizedBox(height: 18),
            _radioField(
              keyName: 'degree',
              label: 'Highest degree completed',
              options: const [
                'High school',
                'Associate',
                'Bachelor’s',
                'Master’s',
                'Doctorate',
                'Other',
              ],
            ),
            const SizedBox(height: 18),
            _radioField(
              keyName: 'profession',
              label: 'Profession',
              options: const [
                'Student',
                'Educator',
                'Healthcare',
                'Business',
                'Other',
              ],
            ),
            const SizedBox(height: 22),
            _sectionTitle(
              'Stay connected',
              'Choose no memberships or subscribe to all three.',
            ),
            const SizedBox(height: 9),
            _membershipField(),
            const SizedBox(height: 20),
            _sectionTitle(
              'Secure your account',
              'Choose a unique password for your profile.',
            ),
            const SizedBox(height: 14),
            _fieldPair(
              isWide,
              _passwordField(
                keyName: 'password',
                label: 'Password',
                controller: _passwordController,
                hidden: _hidePassword,
                onToggle: () => setState(() => _hidePassword = !_hidePassword),
                validator: _validatePassword,
              ),
              _passwordField(
                keyName: 'confirm-password',
                label: 'Confirm password',
                controller: _confirmPasswordController,
                hidden: _hideConfirmPassword,
                onToggle: () => setState(
                  () => _hideConfirmPassword = !_hideConfirmPassword,
                ),
                validator: _validateConfirmation,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                key: const ValueKey('register-button'),
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF245B4A),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Create learner account'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF294538),
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(color: Color(0xFF78837D), fontSize: 12),
        ),
      ],
    );
  }

  Widget _fieldPair(bool isWide, Widget first, Widget second) {
    if (!isWide) {
      return Column(children: [first, const SizedBox(height: 14), second]);
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 14),
        Expanded(child: second),
      ],
    );
  }

  Widget _textField({
    required String keyName,
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    TextCapitalization capitalization = TextCapitalization.sentences,
    String? autofillHint,
  }) {
    return TextFormField(
      key: ValueKey(keyName),
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      autofillHints: autofillHint == null ? null : [autofillHint],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: keyName == 'address',
      ),
      validator: validator,
    );
  }

  Widget _passwordField({
    required String keyName,
    required String label,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      key: ValueKey(keyName),
      controller: controller,
      obscureText: hidden,
      enableSuggestions: false,
      autocorrect: false,
      textInputAction: TextInputAction.next,
      autofillHints: keyName == 'password'
          ? const [AutofillHints.newPassword]
          : null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: IconButton(
          tooltip: hidden ? 'Show $label' : 'Hide $label',
          onPressed: onToggle,
          icon: Icon(
            hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _radioField({
    required String keyName,
    required String label,
    required List<String> options,
  }) {
    return FormField<String>(
      key: ValueKey(keyName),
      validator: (value) => value == null ? 'Choose one option' : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF33483C),
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            RadioGroup<String>(
              groupValue: field.value,
              onChanged: field.didChange,
              child: Wrap(
                spacing: 4,
                runSpacing: 0,
                children: options.map((option) {
                  final optionKey = option
                      .toLowerCase()
                      .replaceAll(RegExp('[^a-z0-9]+'), '-')
                      .replaceAll(RegExp(r'^-|-$'), '');
                  return InkWell(
                    key: ValueKey('$keyName-$optionKey'),
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => field.didChange(option),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Radio<String>(value: option),
                          Text(
                            option,
                            style: const TextStyle(
                              color: Color(0xFF4F5F55),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _membershipField() {
    return FormField<Set<String>>(
      key: const ValueKey('memberships'),
      initialValue: const <String>{},
      validator: (value) {
        final count = value?.length ?? 0;
        if (count != 0 && count != _memberships.length) {
          return 'Select none or all ${_memberships.length} memberships';
        }
        return null;
      },
      builder: (field) {
        final selected = field.value ?? const <String>{};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ..._memberships.map((membership) {
              final isSelected = selected.contains(membership);
              final membershipKey =
                  'membership-${membership.toLowerCase().replaceAll(' ', '-')}';
              void updateMembership(bool? checked) {
                final updated = Set<String>.from(
                  field.value ?? const <String>{},
                );
                if (checked ?? false) {
                  updated.add(membership);
                } else {
                  updated.remove(membership);
                }
                field.didChange(updated);
              }

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Checkbox(
                      key: ValueKey(membershipKey),
                      value: isSelected,
                      onChanged: updateMembership,
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => updateMembership(!isSelected),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 4,
                        ),
                        child: Text(
                          membership,
                          style: const TextStyle(
                            color: Color(0xFF4F5F55),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
            if (field.errorText != null)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 2),
                child: Text(
                  field.errorText!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  String? _validateName(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'This field is required';
    if (name.length < 2 || RegExp(r'\d').hasMatch(name)) {
      return 'Enter a valid name';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email is required';
    final validEmail = RegExp(
      r"^[A-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?(?:\.[A-Z0-9](?:[A-Z0-9-]{0,61}[A-Z0-9])?)+$",
      caseSensitive: false,
    );
    if (!validEmail.hasMatch(email)) return 'Enter a valid email address';
    return null;
  }

  String? _validatePhone(String? value) {
    final phone = value?.trim() ?? '';
    if (phone.isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9 ()-]+$').hasMatch(phone)) {
      return 'Enter a valid phone number';
    }
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Use between 7 and 15 digits';
    }
    return null;
  }

  String? _validateAddress(String? value) {
    final address = value?.trim() ?? '';
    if (address.isEmpty) return 'Address is required';
    if (address.length < 5) return 'Enter a complete address';
    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) return 'Password is required';
    if (password.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'[A-Za-z]').hasMatch(password) ||
        !RegExp(r'\d').hasMatch(password)) {
      return 'Include at least one letter and one number';
    }
    return null;
  }

  String? _validateConfirmation(String? value) {
    if (value == null || value.isEmpty) return 'Confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }
}
