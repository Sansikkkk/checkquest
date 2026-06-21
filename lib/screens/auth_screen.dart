import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isRegister = true;
  bool _isLoading = false;
  final _nicknameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nicknameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (mounted) {
      setState(() => _isLoading = false);
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Dark hero header
            DarkGridBackground(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '// CREATE YOUR AGENT //',
                        style: GoogleFonts.spaceMono(
                          fontSize: 10, letterSpacing: 2, color: AppColors.accent,
                        ),
                      ),
                      const Gap(8),
                      Text(
                        'JOIN THE\nMISSION',
                        style: GoogleFonts.bebasNeue(
                          fontSize: 48, letterSpacing: 4, color: Colors.white, height: .95,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms),

            // Tab switcher
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  border: Border.all(color: AppColors.line, width: 1.5),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    _AuthTab(label: 'REGISTER', isActive: _isRegister, onTap: () => setState(() => _isRegister = true)),
                    _AuthTab(label: 'LOGIN',    isActive: !_isRegister, onTap: () => setState(() => _isRegister = false)),
                  ],
                ),
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 100.ms),

            const Gap(20),

            // Form
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  if (_isRegister) ...[
                    _FormField(
                      label: 'NICKNAME',
                      hint: 'xX_FoodHunter_Xx',
                      controller: _nicknameCtrl,
                    ),
                    const Gap(16),
                  ],
                  _FormField(
                    label: 'EMAIL',
                    hint: 'agent@checkquest.com',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const Gap(16),
                  _FormField(
                    label: 'PASSWORD',
                    hint: '••••••••',
                    controller: _passwordCtrl,
                    obscure: true,
                  ),
                ],
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 200.ms),

            const Gap(16),

            InfoStrip(lines: const [
              '⚡ START AT LEVEL 0',
              '📦 SCAN FIRST RECEIPT TO BEGIN',
              '🏆 EARN XP + 🍾 КРЫШКИ FOR HEALTHY BUYS',
            ])
            .animate()
            .fadeIn(duration: 400.ms, delay: 300.ms),

            const Gap(20),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: PrimaryButton(
                label: _isRegister ? 'DEPLOY AGENT ▶' : 'LOGIN ▶',
                onTap: _submit,
                isLoading: _isLoading,
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms, delay: 400.ms),

            const Gap(40),
          ],
        ),
      ),
    );
  }
}

class _AuthTab extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _AuthTab({required this.label, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isActive ? AppColors.dark : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.dmSans(
                fontSize: 13, fontWeight: FontWeight.w700,
                letterSpacing: 0.6, color: isActive ? Colors.white : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;

  const _FormField({
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.spaceMono(
            fontSize: 10, letterSpacing: 1.5, color: AppColors.muted, fontWeight: FontWeight.w700,
          ),
        ),
        const Gap(7),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: GoogleFonts.dmSans(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.dark),
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }
}
