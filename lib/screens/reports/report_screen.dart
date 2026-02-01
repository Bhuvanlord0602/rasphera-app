import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:csv/csv.dart';
import 'package:share_plus/share_plus.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  late Future<Map<String, dynamic>> _reportDataFuture;

  @override
  void initState() {
    super.initState();
    _reportDataFuture = _fetchReportData();
  }

  Future<Map<String, dynamic>> _fetchReportData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        return _getDefaultReportData();
      }

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      if (!doc.exists) {
        return _getDefaultReportData();
      }

      return doc.data() as Map<String, dynamic>;
    } catch (e) {
      return _getDefaultReportData();
    }
  }

  Map<String, dynamic> _getDefaultReportData() {
    return {
      'memoryScore': 0,
      'attentionScore': 0,
      'processingScore': 0,
      'motorScore': 0,
      'engagementScore': 0,
      'sessionsThisWeek': 0,
      'previousWeekSessions': 0,
      'lastUpdated': DateTime.now(),
      'alertHistory': [],
    };
  }

  double _calculateTrend(int current, int previous) {
    if (previous == 0) return 0;
    return ((current - previous) / previous) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0E273C),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E273C),
        elevation: 0,
        title: const Text(
          'Rasphera presents SANTULAN',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _reportDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE36E21)),
              ),
            );
          }

          final reportData = snapshot.data ?? _getDefaultReportData();
          final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Report Header
                _buildReportHeader(userName, reportData),

                // Report Summary Card
                _buildReportSummaryCard(reportData),

                // Cognitive Performance Metrics
                _buildCognitivePerformanceSection(reportData),

                // Engagement Trends
                _buildEngagementTrendsSection(reportData),

                // Alert History
                _buildAlertHistorySection(reportData),

                // Weekly Comparison
                _buildWeeklyComparisonSection(reportData),

                // Recommendations
                _buildRecommendationsSection(reportData),

                // Export Section
                _buildExportSection(),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildReportHeader(String userName, Map<String, dynamic> data) {
    final lastUpdated = data['lastUpdated'] as DateTime? ?? DateTime.now();
    final formattedDate = DateFormat('MMM d, yyyy').format(lastUpdated);

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.description, color: Color(0xFFE36E21), size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Comprehensive Health Report',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Report for $userName',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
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
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Generated',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedDate,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      'Report Period',
                      style: TextStyle(
                        color: Colors.white60,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 7 Days',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReportSummaryCard(Map<String, dynamic> data) {
    final avgScore = ((data['memoryScore'] ?? 75) +
            (data['attentionScore'] ?? 82) +
            (data['processingScore'] ?? 68) +
            (data['motorScore'] ?? 90) +
            (data['engagementScore'] ?? 85)) /
        5;

    String summaryStatus;
    Color statusColor;

    if (avgScore >= 80) {
      summaryStatus = 'Excellent Overall Health';
      statusColor = const Color(0xFF4CAF50);
    } else if (avgScore >= 70) {
      summaryStatus = 'Good Overall Health';
      statusColor = const Color(0xFF8BC34A);
    } else {
      summaryStatus = 'Needs Attention';
      statusColor = const Color(0xFFFFC107);
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3A52),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Overall Assessment',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0E273C),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text(
                  '${avgScore.toStringAsFixed(1)}%',
                  style: const TextStyle(
                    color: Color(0xFFE36E21),
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  summaryStatus,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: avgScore / 100,
                    minHeight: 8,
                    backgroundColor: Colors.white12,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCognitivePerformanceSection(Map<String, dynamic> data) {
    final metrics = [
      {'name': 'Memory', 'score': (data['memoryScore'] ?? 75).toDouble()},
      {'name': 'Attention', 'score': (data['attentionScore'] ?? 82).toDouble()},
      {
        'name': 'Processing',
        'score': (data['processingScore'] ?? 68).toDouble()
      },
      {'name': 'Motor', 'score': (data['motorScore'] ?? 90).toDouble()},
      {
        'name': 'Engagement',
        'score': (data['engagementScore'] ?? 85).toDouble()
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              const Icon(Icons.show_chart, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Cognitive Performance',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...metrics.map((metric) {
            final score = metric['score'] as double;
            final name = metric['name'] as String;

            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${score.toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Color(0xFFE36E21),
                          fontSize: 12,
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
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        score >= 80
                            ? const Color(0xFF4CAF50)
                            : score >= 70
                                ? const Color(0xFF8BC34A)
                                : const Color(0xFFFFC107),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEngagementTrendsSection(Map<String, dynamic> data) {
    final thisWeek = data['sessionsThisWeek'] ?? 4;
    final lastWeek = data['previousWeekSessions'] ?? 5;
    final trend = _calculateTrend(thisWeek, lastWeek);

    return Container(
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
              const Icon(Icons.trending_up, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Engagement Trends',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTrendCard('This Week', thisWeek.toString(), 'sessions'),
              Container(
                width: 1,
                height: 60,
                color: Colors.white12,
              ),
              _buildTrendCard(
                'Last Week',
                lastWeek.toString(),
                'sessions',
              ),
              Container(
                width: 1,
                height: 60,
                color: Colors.white12,
              ),
              _buildTrendCard(
                'Trend',
                trend > 0 ? '+${trend.toStringAsFixed(0)}%' : '${trend.toStringAsFixed(0)}%',
                trend > 0 ? '📈' : '📉',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTrendCard(String label, String value, String subtext) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE36E21),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtext,
            style: const TextStyle(
              color: Colors.white60,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAlertHistorySection(Map<String, dynamic> data) {
    final alertHistory = (data['alertHistory'] as List?) ?? [];

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              const Icon(Icons.history, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Alert History (Last 7 Days)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (alertHistory.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(
                child: Text(
                  'No alert history available',
                  style: TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ),
            )
          else
            ...alertHistory.asMap().entries.map((entry) {
              final index = entry.key;
              final alert = entry.value as Map<String, dynamic>;
              final emoji =
                  alert['level'] == 'green' ? '🟢' : alert['level'] == 'yellow' ? '🟡' : '🔴';

              return Padding(
                padding: EdgeInsets.only(bottom: index == alertHistory.length - 1 ? 0 : 12),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0E273C),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(emoji, style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              alert['reason'] ?? 'Alert',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              alert['date'] ?? '',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
        ],
      ),
    );
  }

  Widget _buildWeeklyComparisonSection(Map<String, dynamic> data) {
    return Container(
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
              const Icon(Icons.calendar_today, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Weekly Comparison',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0E273C),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildComparisonRow(
                  'Total Sessions',
                  (data['sessionsThisWeek'] ?? 4).toString(),
                  (data['previousWeekSessions'] ?? 5).toString(),
                ),
                const SizedBox(height: 12),
                _buildComparisonRow(
                  'Avg Daily Sessions',
                  ((data['sessionsThisWeek'] ?? 4) / 7).toStringAsFixed(1),
                  ((data['previousWeekSessions'] ?? 5) / 7).toStringAsFixed(1),
                ),
                const SizedBox(height: 12),
                _buildComparisonRow(
                  'Engagement Score',
                  (data['engagementScore'] ?? 85).toString(),
                  '80',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String label, String thisWeek, String lastWeek) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'This: $thisWeek',
                style: const TextStyle(
                  color: Color(0xFFE36E21),
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Last: $lastWeek',
                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendationsSection(Map<String, dynamic> data) {
    final processingScore = (data['processingScore'] ?? 68).toDouble();
    final engagementScore = (data['engagementScore'] ?? 85).toDouble();

    List<String> recommendations = [];
    recommendations.add('✓ Maintain current engagement levels for continued progress');

    if (processingScore < 70) {
      recommendations.add('⚠ Consider cognitive exercises to improve processing speed');
    }

    if (engagementScore < 75) {
      recommendations.add('⚠ Increase activity frequency for better results');
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
              const Icon(Icons.lightbulb, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Recommendations',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...recommendations.map((rec) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                rec,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildExportSection() {
    return Container(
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
              const Icon(Icons.download, color: Color(0xFFE36E21), size: 20),
              const SizedBox(width: 8),
              const Text(
                'Export Report',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Generating PDF...'),
                        backgroundColor: Color(0xFFE36E21),
                      ),
                    );
                    _exportPDF();
                  },
                  icon: const Icon(Icons.picture_as_pdf),
                  label: const Text('PDF'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE36E21),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Generating CSV...'),
                        backgroundColor: Color(0xFFE36E21),
                      ),
                    );
                    _exportCSV();
                  },
                  icon: const Icon(Icons.table_chart),
                  label: const Text('CSV'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE36E21),
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _exportPDF() async {
    try {
      final reportData = await _reportDataFuture;
      final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';
      final pdf = pw.Document();

      pdf.addPage(
        pw.Page(
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Rasphera presents SANTULAN',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Comprehensive Health Report',
                  style: pw.TextStyle(fontSize: 16),
                ),
                pw.Divider(),
                pw.SizedBox(height: 16),
                pw.Text(
                  'Report for: $userName',
                  style: pw.TextStyle(fontSize: 12),
                ),
                pw.Text(
                  'Generated: ${DateFormat('MMM d, yyyy').format(reportData['lastUpdated'] ?? DateTime.now())}',
                  style: pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Overall Assessment',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Average Score: ${(((reportData['memoryScore'] ?? 75) + (reportData['attentionScore'] ?? 82) + (reportData['processingScore'] ?? 68) + (reportData['motorScore'] ?? 90) + (reportData['engagementScore'] ?? 85)) / 5).toStringAsFixed(1)}%',
                  style: pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Cognitive Performance',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Memory: ${reportData['memoryScore'] ?? 75}%',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  'Attention: ${reportData['attentionScore'] ?? 82}%',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  'Processing Speed: ${reportData['processingScore'] ?? 68}%',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  'Motor Coordination: ${reportData['motorScore'] ?? 90}%',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  'Engagement: ${reportData['engagementScore'] ?? 85}%',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.SizedBox(height: 20),
                pw.Text(
                  'Engagement Trends',
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Sessions This Week: ${reportData['sessionsThisWeek'] ?? 4}',
                  style: pw.TextStyle(fontSize: 11),
                ),
                pw.Text(
                  'Sessions Last Week: ${reportData['previousWeekSessions'] ?? 5}',
                  style: pw.TextStyle(fontSize: 11),
                ),
              ],
            );
          },
        ),
      );

      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'SANTULAN_Report_${DateTime.now().toString().split(' ')[0]}.pdf',
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF exported successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting PDF: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _exportCSV() async {
    try {
      final reportData = await _reportDataFuture;
      final userName = FirebaseAuth.instance.currentUser?.displayName ?? 'User';

      List<List<dynamic>> csvData = [
        ['SANTULAN Health Report'],
        [],
        ['Report for', userName],
        ['Generated', DateFormat('MMM d, yyyy').format(reportData['lastUpdated'] ?? DateTime.now())],
        ['Report Period', 'Last 7 Days'],
        [],
        ['Cognitive Performance'],
        ['Memory', reportData['memoryScore'] ?? 75],
        ['Attention', reportData['attentionScore'] ?? 82],
        ['Processing Speed', reportData['processingScore'] ?? 68],
        ['Motor Coordination', reportData['motorScore'] ?? 90],
        ['Engagement', reportData['engagementScore'] ?? 85],
        [],
        ['Engagement Trends'],
        ['Sessions This Week', reportData['sessionsThisWeek'] ?? 4],
        ['Sessions Last Week', reportData['previousWeekSessions'] ?? 5],
        [],
        ['Alert History'],
      ];

      final alertHistory = (reportData['alertHistory'] as List?) ?? [];
      if (alertHistory.isNotEmpty) {
        csvData.add(['Date', 'Level', 'Reason']);
        for (var alert in alertHistory) {
          csvData.add([
            alert['date'] ?? '',
            alert['level'] ?? '',
            alert['reason'] ?? '',
          ]);
        }
      }

      String csv = const ListToCsvConverter().convert(csvData);

      final subject = 'SANTULAN Health Report - ${DateTime.now().toString().split(' ')[0]}';
      await Share.share(
        csv,
        subject: subject,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('CSV data ready to share!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting CSV: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
