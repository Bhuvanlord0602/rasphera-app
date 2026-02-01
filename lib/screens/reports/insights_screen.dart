import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  late Future<Map<String, dynamic>> _userDataFuture;
  
  @override
  void initState() {
    super.initState();
    _userDataFuture = _fetchUserData();
  }

  Future<Map<String, dynamic>> _fetchUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return _getDefaultUserData();
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        return _getDefaultUserData();
      }

      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      return _getDefaultUserData();
    }
  }

  Map<String, dynamic> _getDefaultUserData() {
    return {
      'memoryScore': 0,
      'attentionScore': 0,
      'processingScore': 0,
      'motorScore': 0,
      'engagementScore': 0,
      'sessionsThisWeek': 0,
      'previousWeekSessions': 0,
      'isDefault': true,
    };
  }

  String _determineAlertLevel(Map<String, dynamic> userData) {
    // Check for performance drops or pattern changes
    int memoryScore = userData['memoryScore'] ?? 75;
    int attentionScore = userData['attentionScore'] ?? 82;
    int processingScore = userData['processingScore'] ?? 68;
    int motorScore = userData['motorScore'] ?? 90;
    int engagementScore = userData['engagementScore'] ?? 85;

    int sessionsThisWeek = userData['sessionsThisWeek'] ?? 4;
    int previousWeekSessions = userData['previousWeekSessions'] ?? 5;
    double engagementDropPercent = ((previousWeekSessions - sessionsThisWeek) / previousWeekSessions * 100);

    // Red alert: Multiple indicators shift together (engagement drop + score drop)
    if (engagementDropPercent > 30 && memoryScore < 60) {
      return 'red';
    }
    
    // Yellow alert: Noticeable change in routine or performance
    if (engagementDropPercent > 15 || processingScore < 65) {
      return 'yellow';
    }

    // Green: Patterns remain stable
    return 'green';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E273C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A3A52),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Insights',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          final userData = snapshot.data ?? _getDefaultUserData();
          final alertLevel = _determineAlertLevel(userData);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPurposeCard(),
                _buildUserStatusCard(userData, alertLevel),
                _buildCognitiveOverview(userData),
                _buildCognitiveInsights(userData),
                _buildEngagementInsights(userData),
                _buildBehavioralPatternInsights(userData),
                _buildAlertLevelIndicator(alertLevel),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildUserStatusCard(Map<String, dynamic> userData, String alertLevel) {
    String emoji = '🟢';
    String statusText = 'Stable Patterns';
    if (alertLevel == 'yellow') {
      emoji = '🟡';
      statusText = 'Gentle Attention Needed';
    } else if (alertLevel == 'red') {
      emoji = '🔴';
      statusText = 'Action Suggested';
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE36E21).withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your Status',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
              Text(
                statusText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPurposeCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE36E21).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '🧠 Cognitive Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Meaningful patterns to support your wellbeing. Gentle guidance, never diagnosis.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCognitiveOverview(Map<String, dynamic> userData) {
    final metrics = [
      {'emoji': '🧠', 'name': 'Memory', 'key': 'memoryScore', 'color': 0xFFFF6B9D},
      {'emoji': '👁️', 'name': 'Attention', 'key': 'attentionScore', 'color': 0xFF9B59B6},
      {'emoji': '⚡', 'name': 'Processing', 'key': 'processingScore', 'color': 0xFF3498DB},
      {'emoji': '🎯', 'name': 'Motor', 'key': 'motorScore', 'color': 0xFF27AE60},
      {'emoji': '🎮', 'name': 'Engagement', 'key': 'engagementScore', 'color': 0xFFE36E21},
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cognitive Domains Overview',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Column(
            children: metrics.map((metric) {
              final score = userData[metric['key']] as int? ?? 75;
              final color = Color(metric['color'] as int);
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Text(
                              metric['emoji'] as String,
                              style: const TextStyle(fontSize: 20),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              metric['name'] as String,
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '$score%',
                          style: TextStyle(
                            color: color,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: score / 100,
                        minHeight: 6,
                        backgroundColor: Colors.white.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCognitiveInsights(Map<String, dynamic> userData) {
    final insights = [
      {
        'title': 'Memory Stability Trends',
        'description': 'Memory performance has remained steady this month.',
        'example': 'Consistent recall across sessions',
      },
      {
        'title': 'Attention Consistency',
        'description': 'Your attention span shows stable performance.',
        'example': 'Sustained focus during cognitive activities',
      },
      {
        'title': 'Processing Speed Changes',
        'description': 'Processing speed shows room for improvement.',
        'example': 'Reaction time could benefit from targeted exercises',
      },
      {
        'title': 'Motor Precision Variation',
        'description': 'Motor skills are performing exceptionally well.',
        'example': 'Precise and coordinated movements',
      },
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Cognitive Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: insights.map((insight) {
              return _buildInsightCard(
                insight['title'] as String,
                insight['description'] as String,
                insight['example'] as String,
                0xFF9B59B6,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildEngagementInsights(Map<String, dynamic> userData) {
    final insights = [
      {
        'title': 'Routine Consistency',
        'description': 'You\'re maintaining a steady activity routine.',
        'example': 'Play routine is becoming more regular',
      },
      {
        'title': 'Play Frequency Changes',
        'description': 'Session participation shows stable engagement.',
        'example': 'Consistent engagement over weekends',
      },
      {
        'title': 'Session Duration Shifts',
        'description': 'Session durations are showing positive growth.',
        'example': 'Engagement stayed engaged slightly over weekends',
      },
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Engagement Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: insights.map((insight) {
              return _buildInsightCard(
                insight['title'] as String,
                insight['description'] as String,
                insight['example'] as String,
                0xFFE36E21,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildBehavioralPatternInsights(Map<String, dynamic> userData) {
    final insights = [
      {
        'title': 'Connection Delays',
        'description': 'Longer connection delays observed in recent sessions.',
        'example': 'Slight delays noted but within normal variation',
      },
      {
        'title': 'Abandoned Sessions',
        'description': 'Abandoned sessions remain minimal.',
        'example': 'Consistent participation maintained',
      },
    ];

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Behavioral Pattern Insights',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: insights.map((insight) {
              return _buildInsightCard(
                insight['title'] as String,
                insight['description'] as String,
                insight['example'] as String,
                0xFF3498DB,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightCard(String title, String description, String example, int color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Color(color).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 16,
                decoration: BoxDecoration(
                  color: Color(color),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '• $example',
            style: TextStyle(
              color: Color(color).withOpacity(0.8),
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

Widget _buildAlertLevelIndicator(String alertLevel) {
    final levels = {
      'green': {
        'emoji': '🟢',
        'title': 'Green (Informational)',
        'description': 'Patterns remain stable. Positive reinforcement.',
        'example': 'Your patterns remain stable and healthy',
      },
      'yellow': {
        'emoji': '🟡',
        'title': 'Yellow (Gentle Attention)',
        'description': 'Noticeable change in routine or performance.',
        'example': 'A change in routine was observed. Consider gentle encouragement.',
      },
      'red': {
        'emoji': '🔴',
        'title': 'Red (Action Suggested - NOT ALARMING)',
        'description': 'Multiple indicators shift together. Gentle encouragement needed.',
        'example': 'More effort may help to encourage regular engagement.',
      },
    };

    final currentLevel = levels[alertLevel] ?? levels['green']!;

    return Column(
      children: [
        // Current Alert Level
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A52),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.info, color: Color(0xFFE36E21), size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Your Current Alert Level',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF0E273C),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          currentLevel['emoji'] as String,
                          style: const TextStyle(fontSize: 20),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            currentLevel['title'] as String,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      currentLevel['description'] as String,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      currentLevel['example'] as String,
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Alert Levels Legend
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A3A52),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.help_outline, color: Color(0xFFE36E21), size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Alert Level Guide',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...levels.entries.map((entry) {
                final level = entry.value;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E273C),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              level['emoji'] as String,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                level['title'] as String,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          level['description'] as String,
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ],
    );
  }
}

