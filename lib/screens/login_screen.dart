import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'register_screen.dart';
import 'profile_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Přihlášení proběhlo úspěšně!'),
            backgroundColor: Colors.green,
          ),
        );
        // Navigace na profilovou stránku
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      } on FirebaseAuthException catch (e) {
        String message = 'Chyba přihlášení';
        if (e.code == 'user-not-found') {
          message = 'Uživatel nenalezen';
        } else if (e.code == 'wrong-password') {
          message = 'Špatné heslo';
        } else if (e.code == 'invalid-email') {
          message = 'Neplatný email';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.red,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Chyba: $e'),
            backgroundColor: Colors.red,
          ),
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Stack(
          children: [
            _buildAnimatedBackground(),
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 40),
                      // Logo/Ikona
                      Icon(
                        Icons.lock_outline,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      )
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .scale(delay: 200.ms, duration: 500.ms),
                      const SizedBox(height: 24),
                      // Nadpis
                      Text(
                        'Vítejte zpět!',
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 400.ms, duration: 600.ms)
                          .slideY(begin: -0.3, end: 0),
                      const SizedBox(height: 8),
                      Text(
                        'Přihlaste se do svého účtu',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.black.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 600.ms, duration: 600.ms),
                      const SizedBox(height: 48),
                      // Email field
                      CustomTextField(
                        controller: _emailController,
                        label: 'Email',
                        hint: 'vas@email.com',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Zadejte prosím email';
                          }
                          if (!value.contains('@')) {
                            return 'Zadejte platný email';
                          }
                          return null;
                        },
                      )
                          .animate()
                          .fadeIn(delay: 800.ms, duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      const SizedBox(height: 20),
                      // Password field
                      CustomTextField(
                        controller: _passwordController,
                        label: 'Heslo',
                        hint: '••••••••',
                        icon: Icons.lock_outline,
                        obscureText: _obscurePassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Zadejte prosím heslo';
                          }
                          if (value.length < 6) {
                            return 'Heslo musí mít alespoň 6 znaků';
                          }
                          return null;
                        },
                      )
                          .animate()
                          .fadeIn(delay: 1000.ms, duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      const SizedBox(height: 12),
                      // Zapomenuté heslo
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            // Zde bude logika pro obnovení hesla
                          },
                          child: Text(
                            'Zapomněli jste heslo?',
                            style: GoogleFonts.poppins(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(delay: 1200.ms, duration: 600.ms),
                      const SizedBox(height: 32),
                      // Login button
                      _isLoading
                          ? const CircularProgressIndicator()
                          : CustomButton(
                              text: 'Přihlásit se',
                              onPressed: _handleLogin,
                              icon: Icons.login,
                            )
                              .animate()
                              .fadeIn(delay: 1400.ms, duration: 600.ms)
                              .slideY(begin: 0.3, end: 0)
                              .shimmer(delay: 1600.ms, duration: 2000.ms),
                      const SizedBox(height: 24),
                      // Divider
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.withOpacity(0.3))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              'nebo',
                              style: GoogleFonts.poppins(
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.withOpacity(0.3))),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: 1600.ms, duration: 600.ms),
                      const SizedBox(height: 24),
                      // Social buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSocialButton(Icons.g_mobiledata, Colors.black),
                          const SizedBox(width: 16),
                          _buildSocialButton(Icons.apple, Colors.black),
                          const SizedBox(width: 16),
                          _buildSocialButton(Icons.facebook, const Color(0xFF1877F2)),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: 1800.ms, duration: 600.ms)
                          .scale(delay: 1800.ms),
                      const SizedBox(height: 32),
                      // Register link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Nemáte účet? ',
                            style: GoogleFonts.poppins(
                              color: Colors.black.withOpacity(0.7),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const RegisterScreen(),
                                ),
                              );
                            },
                            child: Text(
                              'Registrovat se',
                              style: GoogleFonts.poppins(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.bold,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      )
                          .animate()
                          .fadeIn(delay: 2000.ms, duration: 600.ms),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialButton(IconData icon, Color color) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: IconButton(
        icon: Icon(icon, color: color),
        onPressed: () {
          // Zde bude logika pro sociální přihlášení
        },
      ),
    );
  }

  Widget _buildAnimatedBackground() {
    final screenWidth = MediaQuery.of(context).size.width;
    return SizedBox.expand(
      child: Stack(
        children: [
          Positioned(
            top: -60,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: screenWidth * 0.35,
                height: screenWidth * 0.35,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0xFFDFF7E6),
                      Color(0xFF2FBF5A),
                    ],
                    stops: [0.0, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF22C55E).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms, duration: 1500.ms).moveY(duration: 8000.ms, begin: 0, end: -15),
            ),
          ),
          Positioned(
            bottom: -70,
            left: -90,
            child: IgnorePointer(
              child: Container(
                width: screenWidth * 0.45,
                height: screenWidth * 0.45,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0xFFE6F7E6),
                      Color(0xFF1F9D4A),
                    ],
                    stops: [0.0, 1.0],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF16A34A).withOpacity(0.25),
                      blurRadius: 25,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 500.ms, duration: 2000.ms).moveY(duration: 10000.ms, begin: 0, end: 20),
            ),
          ),
        ],
      ),
    );
  }
}
