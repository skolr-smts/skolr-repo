import 'package:flutter/material.dart';
import 'dart:ui';
import 'services/auth_service.dart';
void main() {
  runApp(const SkolrApp());
}

// ─────────────────────────────────────────────
//  App
// ─────────────────────────────────────────────
class SkolrApp extends StatelessWidget {
  const SkolrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Skolr',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0D0F14),
        fontFamily: 'SF Pro Display',
      ),
      home: const LoginScreen(),
    );
  }
}

// ─────────────────────────────────────────────
//  Responsive helper
//  Breakpoints:  mobile < 600 dp  |  tablet >= 600 dp
// ─────────────────────────────────────────────
class _R {
  final double screenW;
  final double screenH;

  _R(BuildContext context)
      : screenW = MediaQuery.of(context).size.width,
        screenH = MediaQuery.of(context).size.height;

  bool get isTablet => screenW >= 600;

  // Card constraints
  double get cardMaxWidth => isTablet ? 480.0 : double.infinity;
  double get cardPadding => isTablet ? 36.0 : 24.0;

  // Horizontal screen padding
  double get hPad {
    if (screenW >= 900) return screenW * 0.28;
    if (isTablet) return screenW * 0.12;
    return 24.0;
  }

  // Spacing
  double get topSpace => isTablet ? 72.0 : 52.0;
  double get logoSize => isTablet ? 88.0 : 72.0;
  double get logoRadius => isTablet ? 26.0 : 20.0;
  double get logoIconSize => isTablet ? 46.0 : 38.0;
  double get spaceAfterLogo => isTablet ? 24.0 : 20.0;
  double get spaceAfterSubtitle => isTablet ? 48.0 : 40.0;
  double get spaceAfterCard => isTablet ? 32.0 : 28.0;

  // Typography
  double get brandFontSize => isTablet ? 34.0 : 28.0;
  double get subtitleFontSize => isTablet ? 12.0 : 11.0;
  double get welcomeFontSize => isTablet ? 14.0 : 13.0;
  double get headingFontSize => isTablet ? 26.0 : 22.0;
  double get bodyFontSize => isTablet ? 14.0 : 13.0;
  double get inputFontSize => isTablet ? 15.5 : 14.5;
  double get inputHintFontSize => isTablet ? 15.0 : 14.0;
  double get buttonFontSize => isTablet ? 17.0 : 16.0;
  double get forgotFontSize => isTablet ? 14.5 : 13.5;
  double get badgeFontSize => isTablet ? 13.0 : 12.0;
  double get subBadgeFontSize => isTablet ? 12.0 : 11.0;

  // Field & button heights
  double get fieldHeight => isTablet ? 58.0 : 52.0;
  double get buttonHeight => isTablet ? 58.0 : 54.0;
  double get fieldSpacing => isTablet ? 16.0 : 14.0;

  // Glow sizes
  double get glow1Size => isTablet ? 380.0 : 280.0;
  double get glow2Size => isTablet ? 320.0 : 240.0;
  double get glow3Size => isTablet ? 200.0 : 140.0;

  // Border radii
  double get cardRadius => isTablet ? 28.0 : 24.0;
  double get fieldRadius => isTablet ? 16.0 : 14.0;
  double get buttonRadius => isTablet ? 16.0 : 14.0;

  // Icon sizes
  double get fieldIconSize => isTablet ? 22.0 : 20.0;
  double get badgeIconSize => isTablet ? 17.0 : 15.0;
}

// ─────────────────────────────────────────────
//  Login Screen
// ─────────────────────────────────────────────
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _pulseController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _fadeAnimation =
        CurvedAnimation(parent: _fadeController, curve: Curves.easeOut);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.28),
      end: Offset.zero,
    ).animate(
        CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.0).animate(
        CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pulseController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

 void _handleLogin() async {
  final emailOrId = _emailController.text.trim();
  final password = _passwordController.text;
 
  // ── Basic validation ──────────────────────────────────────────────────────
  if (emailOrId.isEmpty || password.isEmpty) {
    _showSnackbar('Please enter your email/ID and password.', isError: true);
    return;
  }
 
  setState(() => _isLoading = true);
 
  // ── Call the API ──────────────────────────────────────────────────────────
  final result = await AuthService.login(
    emailOrStudentId: emailOrId,
    password: password,
  );
 
  if (!mounted) return;
  setState(() => _isLoading = false);
 
  if (result['success'] == true) {
    // ✅ Login worked — save the token and navigate to home screen
    final String token = result['token'];
    final Map user = result['user'];
 
    _showSnackbar('Welcome back, ${user['name']}! 👋');
 
    // TODO: Save token to shared_preferences for persistent login
    // Then navigate: Navigator.pushReplacementNamed(context, '/home');
  } else {
    // ❌ Login failed — show error message from server
    _showSnackbar(result['message'] ?? 'Login failed.', isError: true);
  }
}

// ── Helper to show a snackbar message ─────────────────────────────────────────
void _showSnackbar(String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: isError ? const Color(0xFFE74C3C) : const Color(0xFF2ECC71),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      margin: const EdgeInsets.all(16),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final r = _R(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0D0F14),
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // ── Ambient background glows ──
          Positioned(
            top: -80,
            left: -60,
            child: _GlowCircle(
              color: const Color(0xFF6C63FF).withOpacity(0.18),
              size: r.glow1Size,
            ),
          ),
          Positioned(
            bottom: 60,
            right: -80,
            child: _GlowCircle(
              color: const Color(0xFF4FACFE).withOpacity(0.12),
              size: r.glow2Size,
            ),
          ),
          Positioned(
            top: r.screenH * 0.3,
            right: 30,
            child: _GlowCircle(
              color: const Color(0xFFFF6B9D).withOpacity(0.07),
              size: r.glow3Size,
            ),
          ),

          // ── Scrollable content ──
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: r.hPad),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        SizedBox(height: r.topSpace),

                        // ── App icon ──
                        ScaleTransition(
                          scale: _pulseAnimation,
                          child: Container(
                            width: r.logoSize,
                            height: r.logoSize,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(r.logoRadius),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF6C63FF), Color(0xFF4FACFE)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      const Color(0xFF6C63FF).withOpacity(0.5),
                                  blurRadius: 24,
                                  spreadRadius: 2,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.school_rounded,
                              color: Colors.white,
                              size: r.logoIconSize,
                            ),
                          ),
                        ),

                        SizedBox(height: r.spaceAfterLogo),

                        // ── Brand name ──
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFFFFFFFF), Color(0xFFB8B8D4)],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ).createShader(bounds),
                          child: Text(
                            'S K O L R',
                            style: TextStyle(
                              fontSize: r.brandFontSize,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 8,
                              color: Colors.white,
                            ),
                          ),
                        ),

                        const SizedBox(height: 6),

                        Text(
                          'STUDENT LOGIN',
                          style: TextStyle(
                            fontSize: r.subtitleFontSize,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 4,
                            color: Colors.white.withOpacity(0.45),
                          ),
                        ),

                        SizedBox(height: r.spaceAfterSubtitle),

                        // ── Login card (centred & width-constrained on tablet) ──
                        Center(
                          child: ConstrainedBox(
                            constraints:
                                BoxConstraints(maxWidth: r.cardMaxWidth),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(r.cardRadius),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(r.cardRadius),
                                    color: const Color(0xFF1A1D27)
                                        .withOpacity(0.85),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.08),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.35),
                                        blurRadius: 40,
                                        offset: const Offset(0, 16),
                                      ),
                                    ],
                                  ),
                                  padding: EdgeInsets.all(r.cardPadding),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Welcome header
                                      Row(
                                        children: [
                                          Text(
                                            'Welcome back ',
                                            style: TextStyle(
                                              fontSize: r.welcomeFontSize,
                                              fontWeight: FontWeight.w600,
                                              color: const Color(0xFF7C83FF),
                                              letterSpacing: 0.2,
                                            ),
                                          ),
                                          Text(
                                            '👋',
                                            style: TextStyle(
                                                fontSize:
                                                    r.welcomeFontSize + 1),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 8),

                                      Text(
                                        'Login to your account',
                                        style: TextStyle(
                                          fontSize: r.headingFontSize,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                          letterSpacing: -0.3,
                                        ),
                                      ),

                                      const SizedBox(height: 6),

                                      Text(
                                        'Enter your credentials to continue learning.',
                                        style: TextStyle(
                                          fontSize: r.bodyFontSize,
                                          color: Colors.white.withOpacity(0.45),
                                          height: 1.4,
                                        ),
                                      ),

                                      SizedBox(height: r.fieldSpacing * 2),

                                      // Email field
                                      _buildTextField(
                                        r: r,
                                        controller: _emailController,
                                        hintText: 'Student ID or Email',
                                        prefixIcon: Icons.mail_outline_rounded,
                                        keyboardType:
                                            TextInputType.emailAddress,
                                      ),

                                      SizedBox(height: r.fieldSpacing),

                                      // Password field
                                      _buildTextField(
                                        r: r,
                                        controller: _passwordController,
                                        hintText: 'Password',
                                        prefixIcon: Icons.lock_outline_rounded,
                                        obscureText: _obscurePassword,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color:
                                                Colors.white.withOpacity(0.3),
                                            size: r.fieldIconSize,
                                          ),
                                          onPressed: () => setState(() =>
                                              _obscurePassword =
                                                  !_obscurePassword),
                                        ),
                                      ),

                                      SizedBox(height: r.fieldSpacing * 2),

                                      // Login button
                                      SizedBox(
                                        width: double.infinity,
                                        height: r.buttonHeight,
                                        child: DecoratedBox(
                                          decoration: BoxDecoration(
                                            borderRadius: BorderRadius.circular(
                                                r.buttonRadius),
                                            gradient: const LinearGradient(
                                              colors: [
                                                Color(0xFF7B6EF6),
                                                Color(0xFF4FACFE),
                                              ],
                                              begin: Alignment.centerLeft,
                                              end: Alignment.centerRight,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF6C63FF)
                                                    .withOpacity(0.45),
                                                blurRadius: 20,
                                                offset: const Offset(0, 8),
                                              ),
                                            ],
                                          ),
                                          child: ElevatedButton(
                                            onPressed: _isLoading
                                                ? null
                                                : _handleLogin,
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  Colors.transparent,
                                              shadowColor: Colors.transparent,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        r.buttonRadius),
                                              ),
                                            ),
                                            child: _isLoading
                                                ? const SizedBox(
                                                    width: 22,
                                                    height: 22,
                                                    child:
                                                        CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2.5,
                                                    ),
                                                  )
                                                : Text(
                                                    'Login',
                                                    style: TextStyle(
                                                      fontSize:
                                                          r.buttonFontSize,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: Colors.white,
                                                      letterSpacing: 0.5,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),

                                      const SizedBox(height: 18),

                                      // Forgot password
                                      Center(
                                        child: TextButton(
                                          onPressed: () {},
                                          style: TextButton.styleFrom(
                                            foregroundColor:
                                                const Color(0xFF7C83FF),
                                            padding: EdgeInsets.zero,
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize
                                                .shrinkWrap,
                                          ),
                                          child: Text(
                                            'Forgot Password?',
                                            style: TextStyle(
                                              fontSize: r.forgotFontSize,
                                              fontWeight: FontWeight.w600,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: r.spaceAfterCard),

                        // ── Security badge ──
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: r.isTablet ? 20 : 16,
                            vertical: r.isTablet ? 12 : 10,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: Colors.white.withOpacity(0.04),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.07),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                color:
                                    const Color(0xFF7C83FF).withOpacity(0.8),
                                size: r.badgeIconSize,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Secure  •  Safe  •  Smart',
                                style: TextStyle(
                                  fontSize: r.badgeFontSize,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white.withOpacity(0.55),
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Your data is protected with Skolr',
                          style: TextStyle(
                            fontSize: r.subBadgeFontSize,
                            color: Colors.white.withOpacity(0.28),
                            letterSpacing: 0.2,
                          ),
                        ),

                        const SizedBox(height: 36),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required _R r,
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    Widget? suffixIcon,
  }) {
    return Container(
      height: r.fieldHeight,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(r.fieldRadius),
        color: Colors.white.withOpacity(0.06),
        border: Border.all(
          color: Colors.white.withOpacity(0.09),
          width: 1,
        ),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        style: TextStyle(
          color: Colors.white,
          fontSize: r.inputFontSize,
          fontWeight: FontWeight.w500,
        ),
        cursorColor: const Color(0xFF7C83FF),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.3),
            fontSize: r.inputHintFontSize,
            fontWeight: FontWeight.w400,
          ),
          prefixIcon: Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Icon(
              prefixIcon,
              color: Colors.white.withOpacity(0.3),
              size: r.fieldIconSize,
            ),
          ),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: r.isTablet ? 18 : 14,
          ),
          isCollapsed: false,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Ambient glow widget
// ─────────────────────────────────────────────
class _GlowCircle extends StatelessWidget {
  final Color color;
  final double size;

  const _GlowCircle({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: size * 0.9,
            spreadRadius: size * 0.2,
          ),
        ],
      ),
    );
  }
}