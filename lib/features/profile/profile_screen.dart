// lib/features/profile/profile_screen.dart
// ignore_for_file: deprecated_member_use, unused_field, unused_import

import 'dart:async';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:yauctor_ai/features/auth/auth_screen.dart';
import 'package:yauctor_ai/features/digital_twin/digital_twin_deep_profile.dart';
import 'package:yauctor_ai/features/digital_twin/digital_twin_setup_screen.dart';
import 'package:yauctor_ai/features/digital_twin/digital_twin_avatar_screen.dart';
import 'package:yauctor_ai/features/profile/profile_edit_screen.dart';
import 'package:yauctor_ai/core/providers/auth_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  // --- Logic State Variables (Keep existing logic) ---
  String _userName = "Traveler";
  String _userEmail = "";
  bool _isLoggedIn = false;
  String? _avatarUrl;
  bool _isLoading = true;
  StreamSubscription<AuthState>? _authSubscription;

  // --- Theme Colors based on Mockup ---
  final Color _bgDarkPurple = const Color(0xFF1E133E);
  final Color _bgIndigo = const Color(0xFF3B2F6E);
  final Color _neonCyan = const Color(0xFF00F0FF);
  final Color _neonPurple = const Color(0xFFBD00FF);
  final Color _softPink = const Color(0xFFFF8FAB);

  @override
  void initState() {
    super.initState();
    _initAuth();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  // --- Auth Logic (Preserved from original) ---
  void _initAuth() {
    _authSubscription = Supabase.instance.client.auth.onAuthStateChange.listen((
      data,
    ) {
      final user = data.session?.user;
      if (user != null) {
        _loadUserData(user);
      } else {
        _resetToGuestMode();
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = Supabase.instance.client.auth.currentUser;
      if (user != null) {
        _loadUserData(user);
      } else {
        _resetToGuestMode();
      }
      setState(() => _isLoading = false);
    });
  }

  Future<void> _loadUserData(User user) async {
    try {
      setState(() {
        _isLoggedIn = true;
        _userEmail = user.email ?? '';
        _userName = "Traveler";
        _avatarUrl = null;
      });

      final prefs = await SharedPreferences.getInstance();
      final savedName = prefs.getString('userName');
      final savedAvatar = prefs.getString('avatarUrl');

      if (savedName != null) setState(() => _userName = savedName);
      if (savedAvatar != null) setState(() => _avatarUrl = savedAvatar);

      try {
        final response = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle()
            .timeout(const Duration(seconds: 5));

        if (response != null) {
          final userName = response['full_name']?.toString();
          final avatarUrl = response['avatar_url']?.toString();

          if (userName != null && userName.isNotEmpty) {
            setState(() => _userName = userName);
            await prefs.setString('userName', userName);
          }
          if (avatarUrl != null) {
            setState(() => _avatarUrl = avatarUrl);
            await prefs.setString('avatarUrl', avatarUrl);
          }
        }
      } catch (e) {
        debugPrint('Error loading from Supabase: $e');
      }
    } catch (e) {
      _resetToGuestMode();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _resetToGuestMode() {
    if (mounted) {
      setState(() {
        _isLoggedIn = false;
        _userName = "Guest User";
        _userEmail = "";
        _avatarUrl = null;
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    try {
      setState(() => _isLoading = true);
      await Supabase.instance.client.auth.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('avatarUrl');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _navigateToAuth() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AuthScreen()),
    );
  }

  void _navigateToProfileEdit() {
    if (!_isLoggedIn) {
      _navigateToAuth();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfileEditScreen()),
    ).then((value) {
      if (value == true) _refreshProfileData();
    });
  }

  // ДОБАВЛЕНО: Переход на экран аватара
  void _navigateToDigitalTwinAvatar() {
    if (!_isLoggedIn) {
      _navigateToAuth();
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DigitalTwinAvatarScreen()),
    );
  }

  Future<void> _refreshProfileData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      await _loadUserData(user);
    } else {
      _resetToGuestMode();
    }
  }

  // --- UI Construction ---

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(currentUserProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (currentUser != null && !_isLoggedIn) {
        _loadUserData(currentUser);
      } else if (currentUser == null && _isLoggedIn) {
        _resetToGuestMode();
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black, // Fallback
      body: Stack(
        children: [
          // 1. Background Gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _bgDarkPurple,
                  const Color(0xFF2A1B54),
                  _bgIndigo,
                  const Color(0xFF4A306D),
                ],
              ),
            ),
          ),

          // 2. Ambient Glow (Blur Orbs)
          Positioned(
            top: -100,
            left: -50,
            child: _buildGlowOrb(_neonPurple, 200),
          ),
          Positioned(
            bottom: 100,
            right: -50,
            child: _buildGlowOrb(_softPink, 150),
          ),
          Positioned(
            top: 200,
            right: -20,
            child: _buildGlowOrb(_neonCyan.withOpacity(0.4), 120),
          ),

          // 3. Main Content
          SafeArea(
            child: Column(
              children: [
                _buildTopNav(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refreshProfileData,
                    color: _neonCyan,
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          // Аватар кликабельный для редактирования профиля
                          _buildAvatarSection(),
                          const SizedBox(height: 30),
                          _buildMainPersonaCard(),
                          const SizedBox(height: 20),
                          _buildQuickActionsRow(),
                          const SizedBox(height: 20),
                          _buildSettingsSection(),
                          const SizedBox(height: 30),
                          _buildLogoutButton(),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGlowOrb(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.3),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.4),
            blurRadius: 100,
            spreadRadius: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildTopNav() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Button (Glass)
          _GlassButton(
            icon: Icons.arrow_back_ios_new_rounded,
            onTap: () => Navigator.of(context).maybePop(),
          ),
          // Notification (Glass)
          _GlassButton(
            icon: Icons.notifications_none_rounded,
            hasBadge: true,
            onTap: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            // Glowing Ring Painter
            SizedBox(
              width: 140,
              height: 140,
              child: CustomPaint(
                painter: _AvatarRingPainter(
                  startColor: _neonCyan,
                  endColor: _neonPurple,
                  progress: 0.75,
                ),
              ),
            ),
            // Avatar Image - кликабельная для редактирования профиля
            GestureDetector(
              onTap: _navigateToProfileEdit, // Редактирование профиля
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _neonPurple.withOpacity(0.4),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: _avatarUrl != null
                      ? Image.network(
                          _avatarUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _buildFallbackAvatar(),
                        )
                      : _buildFallbackAvatar(),
                ),
              ),
            ),
            // Level Badge (Top)
            Positioned(
              top: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white24),
                ),
                child: const Text(
                  "LVL 7",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          _userName,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF00FF88),
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Color(0xFF00FF88), blurRadius: 6)],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "Online",
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFallbackAvatar() {
    return Container(
      color: Colors.white.withOpacity(0.1),
      child: const Icon(Icons.person, color: Colors.white, size: 50),
    );
  }

  Widget _buildMainPersonaCard() {
    return _GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                "AI Persona",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Level Title with Gradient Text
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [_neonCyan, _neonPurple],
            ).createShader(bounds),
            child: const Row(
              children: [
                Icon(Icons.circle_outlined, color: Colors.white, size: 24),
                SizedBox(width: 8),
                Text(
                  "Level 7",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // XP Bar
          Stack(
            children: [
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Container(
                height: 6,
                width: MediaQuery.of(context).size.width * 0.6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_neonCyan, _neonPurple]),
                  borderRadius: BorderRadius.circular(3),
                  boxShadow: [
                    BoxShadow(color: _neonCyan.withOpacity(0.5), blurRadius: 8),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  text: "XP 8500",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                  children: [
                    TextSpan(
                      text: " / 10000",
                      style: TextStyle(color: Colors.white.withOpacity(0.5)),
                    ),
                  ],
                ),
              ),
              Text(
                "85%",
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Chart Section
          SizedBox(
            height: 60,
            width: double.infinity,
            child: CustomPaint(
              painter: _ChartPainter(
                lineColor: _neonCyan,
                fillColor: _neonPurple.withOpacity(0.2),
              ),
            ),
          ),
          Text(
            "7-day activity",
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 11,
            ),
          ),

          const SizedBox(height: 20),

          // Enhance Button - теперь ведет на Digital Twin Avatar
          Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6F4CFF).withOpacity(0.6),
                  const Color(0xFF9E7AFF).withOpacity(0.4),
                ],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6F4CFF).withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _navigateToDigitalTwinAvatar, // Digital Twin Avatar
                borderRadius: BorderRadius.circular(16),
                child: const Center(
                  child: Text(
                    "Digital Twin Avatar",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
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

  Widget _buildQuickActionsRow() {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            title: "Quick\nSetup",
            icon: Icons.bolt_rounded,
            color: const Color(0xFF667EEA),
            onTap: () {
              if (!_isLoggedIn) {
                _navigateToAuth();
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DigitalTwinSetupScreen(),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _ActionCard(
            title: "Deep\nProfile",
            icon: Icons.psychology_rounded,
            color: const Color(0xFFD65DB1),
            onTap: () {
              if (!_isLoggedIn) {
                _navigateToAuth();
                return;
              }
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const DigitalTwinDeepProfileScreen(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      children: [
        _SettingsRow(
          icon: Icons.language,
          title: "Language",
          trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        ),
        const SizedBox(height: 10),
        _SettingsRow(
          icon: Icons.lock_outline,
          title: "Privacy",
          trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        ),
        const SizedBox(height: 10),
        _SettingsRow(
          icon: Icons.help_outline,
          title: "Help Center",
          trailing: const Icon(Icons.chevron_right, color: Colors.white54),
        ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _isLoggedIn ? _logout : _navigateToAuth,
      child: Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isLoggedIn
                ? const Color(0xFFFF5F5F).withOpacity(0.5)
                : _neonCyan.withOpacity(0.5),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (_isLoggedIn ? Colors.red : _neonCyan).withOpacity(0.1),
              blurRadius: 20,
            ),
          ],
        ),
        child: Center(
          child: Text(
            _isLoggedIn ? "Logout" : "Sign In",
            style: TextStyle(
              color: _isLoggedIn ? const Color(0xFFFF8FAB) : _neonCyan,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

// --- Helper Widgets & Painters ---

class _GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withOpacity(0.15),
                Colors.white.withOpacity(0.05),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _GlassButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool hasBadge;

  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.hasBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, color: Colors.white, size: 24),
                if (hasBadge)
                  Positioned(
                    top: 10,
                    right: 12,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF00FF88),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Color(0xFF00FF88), blurRadius: 4),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _GlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: color.withOpacity(0.2), blurRadius: 8),
                ],
              ),
              child: Icon(icon, color: color.withOpacity(0.9), size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 15,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;

  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF7B61FF), size: 22),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// --- Custom Painters ---

class _AvatarRingPainter extends CustomPainter {
  final Color startColor;
  final Color endColor;
  final double progress;

  _AvatarRingPainter({
    required this.startColor,
    required this.endColor,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Background Arc
    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white.withOpacity(0.1);

    canvas.drawArc(rect, 0, 2 * math.pi, false, bgPaint);

    // Active Gradient Arc
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4
      ..shader = SweepGradient(
        colors: [startColor.withOpacity(0.1), startColor, endColor],
        stops: const [0.0, 0.5, 1.0],
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        transform: GradientRotation(-math.pi / 2),
      ).createShader(rect);

    // Draw segment from top (-pi/2)
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _ChartPainter extends CustomPainter {
  final Color lineColor;
  final Color fillColor;

  _ChartPainter({required this.lineColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    // Start slightly off bottom
    path.moveTo(0, size.height * 0.8);

    // Bezier Curve points approximating the image
    path.cubicTo(
      size.width * 0.2,
      size.height * 0.9,
      size.width * 0.3,
      size.height * 0.5,
      size.width * 0.5,
      size.height * 0.6,
    );
    path.cubicTo(
      size.width * 0.7,
      size.height * 0.7,
      size.width * 0.8,
      size.height * 0.2,
      size.width,
      size.height * 0.3,
    );

    // Draw Shadow Line (glow)
    final shadowPaint = Paint()
      ..color = lineColor.withOpacity(0.4)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawPath(path, shadowPaint);

    // Draw Main Line
    canvas.drawPath(path, paint);

    // Draw Dots
    _drawDot(canvas, size.width * 0.5, size.height * 0.6);
    _drawDot(canvas, size.width * 0.75, size.height * 0.42);
    _drawDot(canvas, size.width, size.height * 0.3);

    // Draw Fill Gradient
    final fillPath = Path.from(path);
    fillPath.lineTo(size.width, size.height);
    fillPath.lineTo(0, size.height);
    fillPath.close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [fillColor, fillColor.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, fillPaint);
  }

  void _drawDot(Canvas canvas, double x, double y) {
    final paint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(x, y), 3, paint);
    canvas.drawCircle(
      Offset(x, y),
      6,
      Paint()..color = lineColor.withOpacity(0.3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
