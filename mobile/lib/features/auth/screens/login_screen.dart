import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sfds_mobile/core/constants/user_roles.dart';
import 'package:sfds_mobile/core/theme/app_theme.dart';
import 'package:sfds_mobile/features/auth/providers/auth_provider.dart';
import 'package:sfds_mobile/routes/app_router.dart';

class StaffLoginScreen extends ConsumerStatefulWidget {
  const StaffLoginScreen({super.key});

  @override
  ConsumerState<StaffLoginScreen> createState() => _StaffLoginScreenState();
}

class _StaffLoginScreenState extends ConsumerState<StaffLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey   = GlobalKey<FormState>();
  final _userCtrl  = TextEditingController();
  final _passCtrl  = TextEditingController();
  bool  _obscure   = true;
  late AnimationController _fadeCtrl;
  late Animation<double>   _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fadeCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _fadeCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    ref.read(authProvider.notifier).clearError();
    if (!_formKey.currentState!.validate()) return;

    await ref.read(authProvider.notifier).login(
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
    );

    if (!mounted) return;
    final state = ref.read(authProvider);
    if (state is AuthAuthenticated) {
      _navigateByRole(state.user.role);
    }
  }

  void _navigateByRole(String role) {
    try {
      final route = UserRole.dashboardRoute(role);
      context.go(route);
    } catch (_) {
      context.go(AppRoutes.unauthorized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final isLoading = authState is AuthLoading;
    final errorMsg  = authState is AuthError ? authState.message : null;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded,
              color: AppTheme.textPrimary, size: 20),
          onPressed: () => context.go(AppRoutes.login),
        ),
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeAnim,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(),
                const SizedBox(height: 32),
                _buildFormCard(isLoading, errorMsg),
                const SizedBox(height: 28),
                _buildSubmitButton(isLoading),
                const SizedBox(height: 36),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header ─────────────────────────────────────────────────

  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.primary.withOpacity(0.35),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Staff Login',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Admin · Officer · Cashier · Warehouse',
          style: TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
            fontFamily: 'Poppins',
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            'OFFICIAL GOVERNMENT PORTAL',
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: AppTheme.primary,
              letterSpacing: 1.4,
              fontFamily: 'Poppins',
            ),
          ),
        ),
      ],
    );
  }

  // ── Form ───────────────────────────────────────────────────

  Widget _buildFormCard(bool isLoading, String? errorMsg) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (errorMsg != null) ...[
              _ErrorBanner(message: errorMsg),
              const SizedBox(height: 20),
            ],

            _label('Username'),
            const SizedBox(height: 8),
            TextFormField(
              controller:      _userCtrl,
              enabled:         !isLoading,
              textInputAction: TextInputAction.next,
              style: TextStyle(color: AppTheme.textPrimary, fontFamily: 'Poppins'),
              decoration: _inputDec(
                hint: 'Enter your username',
                icon: Icons.person_outline_rounded,
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Username is required';
                if (v.trim().length < 3) return 'At least 3 characters required';
                return null;
              },
            ),

            const SizedBox(height: 20),

            _label('Password'),
            const SizedBox(height: 8),
            TextFormField(
              controller:      _passCtrl,
              enabled:         !isLoading,
              obscureText:     _obscure,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              style: TextStyle(color: AppTheme.textPrimary, fontFamily: 'Poppins'),
              decoration: _inputDec(
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: AppTheme.textSecondary,
                    size: 20,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Password is required';
                if (v.length < 6) return 'At least 6 characters required';
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Submit Button ──────────────────────────────────────────

  Widget _buildSubmitButton(bool isLoading) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: isLoading ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          disabledBackgroundColor: AppTheme.primary.withOpacity(0.6),
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: AppTheme.primary.withOpacity(0.4),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading
            ? const SizedBox(
                width: 22, height: 22,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5),
              )
            : const Text(
                'Sign In',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                ),
              ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'For authorized staff only.',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary, fontFamily: 'Poppins'),
        ),
        const SizedBox(height: 4),
        Text(
          'Ethiopian Ministry of Agriculture • v1.0.4',
          style: TextStyle(
            fontSize: 11,
            color: AppTheme.textSecondary.withOpacity(0.6),
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }

  // ── Helpers ────────────────────────────────────────────────

  Widget _label(String text) => Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.textPrimary,
          fontFamily: 'Poppins',
        ),
      );

  InputDecoration _inputDec({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText:      hint,
      hintStyle:     TextStyle(color: AppTheme.textSecondary, fontSize: 14),
      prefixIcon:    Icon(icon, color: AppTheme.primary, size: 20),
      suffixIcon:    suffix,
      filled:        true,
      fillColor:     AppTheme.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border:        _border(AppTheme.textSecondary.withOpacity(0.3)),
      enabledBorder: _border(AppTheme.textSecondary.withOpacity(0.3)),
      focusedBorder: _border(AppTheme.primary, width: 2),
      errorBorder:   _border(AppTheme.error),
      focusedErrorBorder: _border(AppTheme.error, width: 2),
      errorStyle: const TextStyle(fontFamily: 'Poppins', fontSize: 12),
    );
  }

  OutlineInputBorder _border(Color c, {double width = 1.2}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: c, width: width),
      );
}

// ── Error Banner ───────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.error.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: AppTheme.error, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: AppTheme.error,
                fontSize: 13,
                fontFamily: 'Poppins',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
