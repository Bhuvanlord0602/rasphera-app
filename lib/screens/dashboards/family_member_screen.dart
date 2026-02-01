import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import 'dart:math' as math;
import '../analysis/memory_analysis_screen.dart';
import '../analysis/attention_analysis_screen.dart';
import '../analysis/processing_analysis_screen.dart';
import '../analysis/motor_analysis_screen.dart';
import '../analysis/engagement_analysis_screen.dart';
import '../reports/insights_screen.dart';
import '../reports/trends_screen.dart';
import '../reports/report_screen.dart';

class FamilyMemberScreen extends StatefulWidget {
  const FamilyMemberScreen({Key? key}) : super(key: key);

  @override
  State<FamilyMemberScreen> createState() => _FamilyMemberScreenState();
}

class _FamilyMemberScreenState extends State<FamilyMemberScreen> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _glowController;
  
  // Sample data for insight orbs
  final List<InsightOrb> orbs = [
    InsightOrb(name: '🧠', value: 0.0, color: Color(0xFFE91E63)),
    InsightOrb(name: '👁️', value: 0.0, color: Color(0xFF9C27B0)),
    InsightOrb(name: '⚡', value: 0.0, color: Color(0xFF2196F3)),
    InsightOrb(name: '🎯', value: 0.0, color: Color(0xFF4CAF50)),
    InsightOrb(name: '🎮', value: 0.0, color: Color(0xFFFF9800)),
  ];

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat(reverse: true);
    
    _glowController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0E273C),
              Color(0xFF1A3A52),
              Color(0xFF2C5F7F),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: SingleChildScrollView(
                  physics: BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      _buildCharacterHero(),
                      SizedBox(height: 30),
                      _buildInsightOrbs(),
                      SizedBox(height: 30),
                      _buildDailyMessage(),
                      SizedBox(height: 20),
                      _buildGentleNudge(),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rasphera presents',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                'SANTULAN',
                style: TextStyle(
                  color: Color(0xFFE36E21),
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          Spacer(),
          IconButton(
            icon: Icon(Icons.notifications_outlined, color: Colors.white70),
            onPressed: () {},
          ),
          IconButton(
            icon: Icon(Icons.menu, color: Colors.white),
            onPressed: () => _showMenu(context),
          ),
        ],
      ),
    );
  }

  Widget _buildCharacterHero() {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, math.sin(_floatController.value * 2 * math.pi) * 8),
          child: Container(
            height: 200,
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Glow effect
                AnimatedBuilder(
                  animation: _glowController,
                  builder: (context, child) {
                    return Container(
                      width: 150 + (_glowController.value * 20),
                      height: 150 + (_glowController.value * 20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color(0xFFE36E21).withOpacity(0.3 * _glowController.value),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    );
                  },
                ),
                // Character circle
                Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFE36E21),
                        Color(0xFFFF9F5A),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFE36E21).withOpacity(0.5),
                        blurRadius: 25,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '😊',
                      style: TextStyle(fontSize: 55),
                    ),
                  ),
                ),
                // Character state indicator
                Positioned(
                  bottom: 35,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      'Stable & Balanced',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInsightOrbs() {
    return Container(
      height: 440,
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final centerX = constraints.maxWidth / 2;
          final centerY = 180.0;
          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              // Center text
              Positioned(
                left: 0,
                right: 0,
                top: centerY - 30,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Today\'s Insights',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Tap to explore',
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              // Orbs positioned in a circle
              ...List.generate(orbs.length, (index) {
                final angle = (index * 2 * math.pi / orbs.length) - math.pi / 2;
                final radius = 120.0;
                return _buildFloatingOrb(orbs[index], angle, radius, index, centerX, centerY);
              }),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFloatingOrb(InsightOrb orb, double angle, double radius, int index, double centerX, double centerY) {
    return AnimatedBuilder(
      animation: _floatController,
      builder: (context, child) {
        final floatOffset = math.sin((_floatController.value + index * 0.2) * 2 * math.pi) * 6;
        final x = centerX + math.cos(angle) * radius;
        final y = centerY + math.sin(angle) * radius + floatOffset;
        
        return Positioned(
          left: x - 45,
          top: y - 50,
          child: GestureDetector(
            onTap: () => _showOrbDetail(orb),
            child: SizedBox(
              width: 90,
              height: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: orb.color.withOpacity(0.15),
                      border: Border.all(
                        color: orb.color.withOpacity(0.6),
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: orb.color.withOpacity(0.4),
                          blurRadius: 15,
                          spreadRadius: 1,
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Stack(
                        children: [
                          // Fill level indicator
                          Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: 72 * orb.value,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    orb.color.withOpacity(0.6),
                                    orb.color,
                                  ],
                                ),
                              ),
                            ),
                          ),
                          // Percentage
                          Center(
                            child: Text(
                              '${(orb.value * 100).toInt()}%',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black26,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Text(
                    orb.name,
                    style: TextStyle(
                      fontSize: 19,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDailyMessage() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withOpacity(0.1),
            Colors.white.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline, color: Color(0xFFE36E21), size: 24),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Daily Insight',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Text(
            '"Steady play is supporting balance."',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 15,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildGentleNudge() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Color(0xFFE36E21).withOpacity(0.15),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Color(0xFFE36E21).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFFE36E21).withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.accessibility_new, color: Color(0xFFE36E21), size: 24),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              '10 minutes of play today may refresh focus.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.85),
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrbDetail(InsightOrb orb) {
    Widget? analysisScreen;
    
    // Map emoji orbs to analysis screens
    if (orb.name == '🧠') {
      analysisScreen = const MemoryAnalysisScreen();
    } else if (orb.name == '👁️') {
      analysisScreen = const AttentionAnalysisScreen();
    } else if (orb.name == '⚡') {
      analysisScreen = const ProcessingAnalysisScreen();
    } else if (orb.name == '🎯') {
      analysisScreen = const MotorAnalysisScreen();
    } else if (orb.name == '🎮') {
      analysisScreen = const EngagementAnalysisScreen();
    }
    
    if (analysisScreen != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => analysisScreen!),
      );
    }
  }

  void _showMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1A3A52),
              Color(0xFF0E273C),
            ],
          ),
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.dashboard, color: Color(0xFFE36E21)),
              title: Text('Dashboard', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.trending_up, color: Colors.white70),
              title: Text('Trends', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TrendsScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.psychology, color: Colors.white70),
              title: Text('Insights', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const InsightsScreen()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.article, color: Colors.white70),
              title: Text('Reports', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReportScreen()),
                );
              },
            ),
            Divider(color: Colors.white24),
            ListTile(
              leading: Icon(Icons.settings, color: Colors.white70),
              title: Text('Settings', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                try {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Logout failed: $e')),
                    );
                  }
                }
              },
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class InsightOrb {
  final String name;
  final double value; // 0.0 to 1.0
  final Color color;

  InsightOrb({required this.name, required this.value, required this.color});
}
