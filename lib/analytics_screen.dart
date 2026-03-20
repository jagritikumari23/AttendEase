import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  @override
  _AnalyticsScreenState createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  List<Map<String, dynamic>> attendanceHistory = [];
  Map<String, Map<String, dynamic>> subjectStats = {};

  @override
  void initState() {
    super.initState();
    _loadAnalyticsData();
  }

  Future<void> _loadAnalyticsData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load attendance history
    final historyString = prefs.getStringList('attendanceHistory') ?? [];
    final history = historyString.map((item) {
      final parts = item.split('|');
      return {
        'date': parts[0],
        'time': parts[1],
        'dateTime': DateTime.parse(parts[0]),
      };
    }).toList();

    // Load subject stats
    final subjects = ['math', 'physics', 'chemistry', 'computer', 'english'];
    final stats = <String, Map<String, dynamic>>{};
    
    for (final subject in subjects) {
      final total = prefs.getInt('${subject}_total') ?? 0;
      final attended = prefs.getInt('${subject}_attended') ?? 0;
      final percentage = total > 0 ? (attended / total) * 100 : 0.0;
      
      stats[subject] = {
        'total': total,
        'attended': attended,
        'percentage': percentage,
      };
    }

    setState(() {
      attendanceHistory = history;
      subjectStats = stats;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Attendance Analytics',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue[600]!, Colors.blue[50]!],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // Weekly Trend Chart
                  _buildWeeklyTrendChart(),
                  SizedBox(height: 20),
                  
                  // Subject Performance Chart
                  _buildSubjectPerformanceChart(),
                  SizedBox(height: 20),
                  
                  // Attendance Distribution
                  _buildAttendanceDistribution(),
                  SizedBox(height: 20),
                  
                  // Key Insights
                  _buildKeyInsights(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklyTrendChart() {
    final weeklyData = _getWeeklyData();
    
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Weekly Attendance Trend',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
                        return Text(
                          days[value.toInt()] ?? '',
                          style: GoogleFonts.poppins(fontSize: 12),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: weeklyData.asMap().entries.map((entry) {
                      return FlSpot(entry.key.toDouble(), entry.value.toDouble());
                    }).toList(),
                    isCurved: true,
                    color: Colors.blue[600],
                    barWidth: 3,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.blue[100]!,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectPerformanceChart() {
    final subjectNames = {
      'math': 'Math',
      'physics': 'Physics',
      'chemistry': 'Chem',
      'computer': 'CS',
      'english': 'English'
    };
    
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Subject Performance',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final subjects = ['Math', 'Phys', 'Chem', 'CS', 'Eng'];
                        return Text(
                          subjects[value.toInt()] ?? '',
                          style: GoogleFonts.poppins(fontSize: 12),
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                barGroups: subjectStats.entries.map((entry) {
                  final index = ['math', 'physics', 'chemistry', 'computer', 'english'].indexOf(entry.key);
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value['percentage'],
                        color: _getAttendanceColor(entry.value['percentage']),
                        width: 20,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttendanceDistribution() {
    final above75 = subjectStats.values.where((stats) => stats['percentage'] >= 75).length;
    final below75 = subjectStats.values.where((stats) => stats['percentage'] < 75).length;
    
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Attendance Distribution',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        value: above75.toDouble(),
                        color: Colors.green,
                        title: 'Above 75%',
                        radius: 50,
                      ),
                      PieChartSectionData(
                        value: below75.toDouble(),
                        color: Colors.red,
                        title: 'Below 75%',
                        radius: 50,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildLegendItem('Above 75%', Colors.green, above75),
                    _buildLegendItem('Below 75%', Colors.red, below75),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKeyInsights() {
    final totalAttendance = attendanceHistory.length;
    final avgPercentage = subjectStats.isEmpty ? 0.0 : 
        subjectStats.values.map((s) => s['percentage']).reduce((a, b) => a + b) / subjectStats.length;
    final bestSubject = _getBestSubject();
    final worstSubject = _getWorstSubject();
    
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Insights',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: 15),
          _buildInsightItem('Total Classes Attended', totalAttendance.toString(), Icons.calendar_today),
          _buildInsightItem('Average Attendance', '${avgPercentage.toStringAsFixed(1)}%', Icons.percent),
          _buildInsightItem('Best Subject', bestSubject, Icons.emoji_events),
          _buildInsightItem('Needs Improvement', worstSubject, Icons.warning),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, int count) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10),
          Text(
            '$label: $count',
            style: GoogleFonts.poppins(fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightItem(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue[600], size: 20),
          SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  List<int> _getWeeklyData() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weeklyData = List.filled(7, 0);
    
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      final dayString = DateFormat('yyyy-MM-dd').format(day);
      
      weeklyData[i] = attendanceHistory.where((record) {
        final recordDate = record['date'] as String;
        return recordDate == dayString;
      }).length;
    }
    
    return weeklyData;
  }

  Color _getAttendanceColor(double percentage) {
    if (percentage >= 75) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getBestSubject() {
    if (subjectStats.isEmpty) return 'N/A';
    final bestEntry = subjectStats.entries.reduce((a, b) => 
        a.value['percentage'] > b.value['percentage'] ? a : b);
    final subjectNames = {
      'math': 'Mathematics',
      'physics': 'Physics',
      'chemistry': 'Chemistry',
      'computer': 'Computer Science',
      'english': 'English'
    };
    return subjectNames[bestEntry.key] ?? 'N/A';
  }

  String _getWorstSubject() {
    if (subjectStats.isEmpty) return 'N/A';
    final worstEntry = subjectStats.entries.reduce((a, b) => 
        a.value['percentage'] < b.value['percentage'] ? a : b);
    final subjectNames = {
      'math': 'Mathematics',
      'physics': 'Physics',
      'chemistry': 'Chemistry',
      'computer': 'Computer Science',
      'english': 'English'
    };
    return subjectNames[worstEntry.key] ?? 'N/A';
  }
}
