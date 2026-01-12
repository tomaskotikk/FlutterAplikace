import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'profile_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      if (_passwordController.text != _confirmPasswordController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hesla se neshodují!'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      try {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

        // Aktualizace display name
        await FirebaseAuth.instance.currentUser?.updateDisplayName(_nameController.text.trim());

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registrace proběhla úspěšně!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const ProfileScreen()),
        );
      } on FirebaseAuthException catch (e) {
        String message = 'Chyba registrace';
        switch (e.code) {
          case 'weak-password':
            message = 'Heslo je příliš slabé';
            break;
          case 'email-already-in-use':
            message = 'Email je již používán';
            break;
          case 'invalid-email':
            message = 'Neplatný email';
            break;
          case 'network-request-failed':
            message = 'Chyba připojení k internetu';
            break;
          case 'too-many-requests':
            message = 'Příliš mnoho pokusů, zkuste to později';
            break;
          case 'operation-not-allowed':
            message = 'Registrace není povolena';
            break;
          case 'requires-recent-login':
            message = 'Vyžadováno recentní přihlášení';
            break;
          default:
            message = 'Chyba registrace: ${e.message ?? e.code}';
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
            content: Text('Neočekávaná chyba: $e'),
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
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Stack(
          children: [
            // Same background as login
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
            SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      // Back button
                      Align(
                        alignment: Alignment.topLeft,
                        child: IconButton(
                          icon: Icon(Icons.arrow_back, color: Colors.black),
                          onPressed: () => Navigator.pop(context),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms),
                      const SizedBox(height: 20),
                      // Logo/Ikona
                      Icon(
                        Icons.person_add_outlined,
                        size: 80,
                        color: Theme.of(context).colorScheme.primary,
                      )
                          .animate()
                          .fadeIn(duration: 600.ms)
                          .scale(delay: 200.ms, duration: 500.ms),
                      const SizedBox(height: 24),
                      // Nadpis
                      Text(
                        'Vytvořte účet',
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
                        'Zaregistrujte se do aplikace',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: Colors.black.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 600.ms, duration: 600.ms),
                      const SizedBox(height: 48),
                      // Name field
                      CustomTextField(
                        controller: _nameController,
                        label: 'Jméno',
                        hint: 'Vaše jméno',
                        icon: Icons.person_outline,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Zadejte prosím jméno';
                          }
                          return null;
                        },
                      )
                          .animate()
                          .fadeIn(delay: 700.ms, duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      const SizedBox(height: 20),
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
                      const SizedBox(height: 20),
                      // Confirm Password field
                      CustomTextField(
                        controller: _confirmPasswordController,
                        label: 'Potvrzení hesla',
                        hint: '••••••••',
                        icon: Icons.lock_outline,
                        obscureText: _obscureConfirmPassword,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscureConfirmPassword = !_obscureConfirmPassword;
                            });
                          },
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Potvrďte prosím heslo';
                          }
                          return null;
                        },
                      )
                          .animate()
                          .fadeIn(delay: 1200.ms, duration: 600.ms)
                          .slideX(begin: -0.2, end: 0),
                      const SizedBox(height: 12),
                      // Terms
                      Text(
                        'Registrací souhlasíte s podmínkami',
                        style: GoogleFonts.poppins(
                          color: Colors.black.withOpacity(0.7),
                          fontSize: 12,
                        ),
                        textAlign: TextAlign.center,
                      )
                          .animate()
                          .fadeIn(delay: 1400.ms, duration: 600.ms),
                      const SizedBox(height: 32),
                      // Register button
                      _isLoading
                          ? const CircularProgressIndicator()
                          : CustomButton(
                              text: 'Registrovat se',
                              onPressed: _handleRegister,
                              icon: Icons.person_add,
                            )
                              .animate()
                              .fadeIn(delay: 1600.ms, duration: 600.ms)
                              .slideY(begin: 0.3, end: 0)
                              .shimmer(delay: 1800.ms, duration: 2000.ms),
                      const SizedBox(height: 24),
                      // Login link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Již máte účet? ',
                            style: GoogleFonts.poppins(
                              color: Colors.black.withOpacity(0.7),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            child: Text(
                              'Přihlásit se',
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
                          .fadeIn(delay: 1800.ms, duration: 600.ms),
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
}
