
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import 'register_page.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  static const Color cream = Color(0xFFFFF9F1);
  static const Color terracotta = Color(0xFFB96848);
  static const Color darkBrown = Color(0xFF382D27);
  static const Color beige = Color(0xFFF1E5D6);
  static const Color mutedBrown = Color(0xFF968477);

  void _login() async {
    setState(() => _isLoading = true);

    // LOGIC LOGIN ASLI
    final result = await ApiService.login(
      _emailController.text,
      _passwordController.text,
    );

    if (!mounted) return;

    setState(() => _isLoading = false);

    if (result['status']) {
      // Ambil role dari SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final role = prefs.getString('role');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login Berhasil sebagai $role'),
          backgroundColor: terracotta,
        ),
      );

      // Navigasi asli
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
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
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFB2A69B),
        fontSize: 13,
        fontWeight: FontWeight.w400,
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
        vertical: 15,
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
                  'assets/rajut.png',
                  width: 165,
                  height: 165,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 28),

                const Text(
                  'CRAFTED TO BE\nKEPT FOREVER.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'CormorantGaramond',
                    fontSize: 31,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.2,
                    color: darkBrown,
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  width: 35,
                  height: 1,
                  color: terracotta,
                ),

                const SizedBox(height: 15),

                const Text(
                  'Discover thoughtful creations,\n'
                  'made one stitch at a time.',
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
                'EST. KNOT & CO.',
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

  Widget _buildLoginForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // MOBILE BRAND
        LayoutBuilder(
          builder: (context, constraints) {
            return Center(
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
            );
          },
        ),

        const SizedBox(height: 43),

        const Text(
          'Welcome back.',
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
          'Sign in to explore our handmade collection.',
          style: TextStyle(
            fontSize: 12.5,
            height: 1.6,
            color: mutedBrown,
          ),
        ),

        const SizedBox(height: 32),

        // EMAIL
        const Text(
          'Email address',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: darkBrown,
          ),
        ),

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

        const SizedBox(height: 21),

        // PASSWORD
        const Text(
          'Password',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: darkBrown,
          ),
        ),

        const SizedBox(height: 9),

        TextField(
          controller: _passwordController,
          obscureText: true,
          style: const TextStyle(
            fontSize: 13,
            color: darkBrown,
          ),
          decoration: _inputDecoration(
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
          ),
        ),

        const SizedBox(height: 29),

        // SIGN IN BUTTON
        SizedBox(
          width: double.infinity,
          height: 47,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _login,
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
                        'SIGN IN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      SizedBox(width: 9),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 26),

        // DIVIDER
        const Row(
          children: [
            Expanded(
              child: Divider(
                color: beige,
                thickness: 1,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 13),
              child: Text(
                'NEW TO KNOT & CO?',
                style: TextStyle(
                  fontSize: 9,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                  color: mutedBrown,
                ),
              ),
            ),
            Expanded(
              child: Divider(
                color: beige,
                thickness: 1,
              ),
            ),
          ],
        ),

        const SizedBox(height: 17),

        // REGISTER
        SizedBox(
          width: double.infinity,
          height: 45,
          child: OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const RegisterPage(),
                ),
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: darkBrown,
              side: const BorderSide(
                color: beige,
                width: 1.2,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
            ),
            child: const Text(
              'CREATE AN ACCOUNT',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 1,
              ),
            ),
          ),
        ),

        const SizedBox(height: 28),

        const Center(
          child: Text(
            'A COLLECTION OF THINGS MADE WITH CARE.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 8,
              letterSpacing: 1.3,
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
                            vertical: 35,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 360,
                            ),
                            child: _buildLoginForm(),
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
                    vertical: 30,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 390,
                    ),
                    child: _buildLoginForm(),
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
