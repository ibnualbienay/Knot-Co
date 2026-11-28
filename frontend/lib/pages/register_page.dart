
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  String _selectedRole = 'customer';
  bool _isLoading = false;

  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  // REGISTER LOGIC ASLI
  void _register() async {
    setState(() => _isLoading = true);

    final result = await ApiService.register(
      _usernameController.text,
      _emailController.text,
      _passwordController.text,
      _selectedRole,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['status']) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: terracotta,
        ),
      );

      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message']),
          backgroundColor: darkBrown,
        ),
      );
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // INPUT DECORATION
  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        fontSize: 13,
        color: Color(0xFFB2A69B),
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: mutedBrown,
      ),
      prefixIconConstraints: const BoxConstraints(
        minWidth: 46,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: beige),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: beige,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(
          color: terracotta,
          width: 1.3,
        ),
      ),
    );
  }

  // FIELD LABEL
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: darkBrown,
      ),
    );
  }

  // BRAND PANEL DESKTOP
  Widget _buildBrandPanel() {
    return Container(
      color: beige,
      padding: const EdgeInsets.symmetric(
        horizontal: 38,
        vertical: 35,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          const Spacer(),

          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 165,
                  height: 165,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 28),

                const Text(
                  'MADE BY HAND.\nMADE TO MATTER.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 29,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                    color: darkBrown,
                  ),
                ),

                const SizedBox(height: 16),

                Container(
                  width: 35,
                  height: 1,
                  color: terracotta,
                ),

                const SizedBox(height: 16),

                const Text(
                  'A place for thoughtful creations\n'
                  'and the people behind them.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.8,
                    color: mutedBrown,
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'HANDMADE COLLECTION',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                  color: mutedBrown,
                ),
              ),
              Text(
                'EST. KNOT & CO',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 1,
                  color: mutedBrown,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // REGISTER FORM
  Widget _buildRegisterForm({bool showMobileBrand = true}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // MOBILE BRAND
        if (showMobileBrand) ...[
          Center(
            child: Column(
              children: [
                Image.asset(
                  'assets/logo.png',
                  width: 95,
                  height: 95,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 12),

                const Text(
                  'KNOT & CO',
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2.5,
                    color: darkBrown,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 36),
        ],

        // TITLE
        const Text(
          'Create account.',
          style: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 27,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
            color: darkBrown,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Join our community of handmade enthusiasts.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: mutedBrown,
          ),
        ),

        const SizedBox(height: 27),

        // USERNAME
        _buildLabel('Username'),

        const SizedBox(height: 9),

        TextField(
          controller: _usernameController,
          style: const TextStyle(
            fontSize: 13,
            color: darkBrown,
          ),
          decoration: _inputDecoration(
            hint: 'Enter your username',
            icon: Icons.person_outline_rounded,
          ),
        ),

        const SizedBox(height: 19),

        // EMAIL
        _buildLabel('Email address'),

        const SizedBox(height: 9),

        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(
            fontSize: 13,
            color: darkBrown,
          ),
          decoration: _inputDecoration(
            hint: 'Enter your email',
            icon: Icons.mail_outline_rounded,
          ),
        ),

        const SizedBox(height: 19),

        // PASSWORD
        _buildLabel('Password'),

        const SizedBox(height: 9),

        TextField(
          controller: _passwordController,
          obscureText: true,
          style: const TextStyle(
            fontSize: 13,
            color: darkBrown,
          ),
          decoration: _inputDecoration(
            hint: 'Create a password',
            icon: Icons.lock_outline_rounded,
          ),
        ),

        const SizedBox(height: 19),

        // ROLE
        _buildLabel('Register as'),

        const SizedBox(height: 9),

        DropdownButtonFormField<String>(
          value: _selectedRole,
          isExpanded: true,
          style: const TextStyle(
            fontSize: 13,
            color: darkBrown,
          ),
          dropdownColor: Colors.white,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: mutedBrown,
          ),
          decoration: _inputDecoration(
            hint: 'Select account type',
            icon: Icons.group_outlined,
          ),
          items: const [
            DropdownMenuItem(
              value: 'customer',
              child: Text('Customer'),
            ),
            DropdownMenuItem(
              value: 'owner',
              child: Text('Seller'),
            ),
          ],
          onChanged: (value) {
            setState(() {
              _selectedRole = value!;
            });
          },
        ),

        const SizedBox(height: 27),

        // CREATE ACCOUNT BUTTON
        SizedBox(
          width: double.infinity,
          height: 47,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _register,
            style: ElevatedButton.styleFrom(
              backgroundColor: terracotta,
              disabledBackgroundColor:
                  terracotta.withOpacity(0.6),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    width: 19,
                    height: 19,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'CREATE ACCOUNT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.1,
                        ),
                      ),
                      SizedBox(width: 9),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 25),

        // LOGIN REDIRECT
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Already have an account?',
              style: TextStyle(
                fontSize: 11,
                color: mutedBrown,
              ),
            ),

            const SizedBox(width: 5),

            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Sign in',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: terracotta,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        const Center(
          child: Text(
            'A COLLECTION OF THINGS MADE WITH CARE.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8,
              letterSpacing: 1.2,
              color: mutedBrown,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
  data: Theme.of(context).copyWith(
    textTheme: Theme.of(context).textTheme.apply(
      fontFamily: 'DMSans',
    ),
    primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
      fontFamily: 'DMSans',
    ),
  ),
  child: Scaffold(
        backgroundColor: cream,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final bool isDesktop =
                  constraints.maxWidth >= 850;

              if (isDesktop) {
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _buildBrandPanel(),
                    ),

                    Expanded(
                      flex: 5,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 45,
                            vertical: 30,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 380,
                            ),
                            child: _buildRegisterForm(
                              showMobileBrand: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal:
                        constraints.maxWidth > 550 ? 75 : 27,
                    vertical: 25,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 390,
                    ),
                    child: _buildRegisterForm(),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
