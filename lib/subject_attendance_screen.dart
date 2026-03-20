import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Subject {
  final String id;
  final String name;
  final String teacher;
  final String schedule;

  Subject({
    required this.id,
    required this.name,
    required this.teacher,
    required this.schedule,
  });
}

class SubjectAttendanceScreen extends StatefulWidget {
  @override
  _SubjectAttendanceScreenState createState() => _SubjectAttendanceScreenState();
}

class _SubjectAttendanceScreenState extends State<SubjectAttendanceScreen> {
  List<Subject> subjects = [];
  Map<String, Map<String, dynamic>> subjectStats = {};

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _loadSubjectAttendance();
  }

  Future<void> _loadSubjects() async {
    // Default subjects - in real app, this would come from backend
    setState(() {
      subjects = [
        Subject(id: 'math', name: 'Mathematics', teacher: 'Dr. Smith', schedule: 'Mon, Wed, Fri'),
        Subject(id: 'physics', name: 'Physics', teacher: 'Prof. Johnson', schedule: 'Tue, Thu'),
        Subject(id: 'chemistry', name: 'Chemistry', teacher: 'Dr. Brown', schedule: 'Mon, Tue, Thu'),
        Subject(id: 'computer', name: 'Computer Science', teacher: 'Mr. Davis', schedule: 'Wed, Fri'),
        Subject(id: 'english', name: 'English', teacher: 'Ms. Wilson', schedule: 'Mon, Tue, Wed, Thu, Fri'),
      ];
    });
  }

  Future<void> _loadSubjectAttendance() async {
    final prefs = await SharedPreferences.getInstance();
    final stats = <String, Map<String, dynamic>>{};
    
    for (final subject in subjects) {
      final total = prefs.getInt('${subject.id}_total') ?? 0;
      final attended = prefs.getInt('${subject.id}_attended') ?? 0;
      final percentage = total > 0 ? (attended / total) * 100 : 0.0;
      
      stats[subject.id] = {
        'total': total,
        'attended': attended,
        'percentage': percentage,
      };
    }
    
    setState(() {
      subjectStats = stats;
    });
  }

  Color _getAttendanceColor(double percentage) {
    if (percentage >= 75) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Subject Attendance',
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
            child: Column(
              children: [
                // Overall Stats Card
                Container(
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
                    children: [
                      Text(
                        'Overall Attendance',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildOverallStat('Total Subjects', subjects.length.toString(), Icons.book),
                          _buildOverallStat('Above 75%', _getSubjectsAbove75().toString(), Icons.check_circle),
                          _buildOverallStat('Below 75%', _getSubjectsBelow75().toString(), Icons.warning),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),
                
                // Subject List
                Expanded(
                  child: ListView.builder(
                    itemCount: subjects.length,
                    itemBuilder: (context, index) {
                      final subject = subjects[index];
                      final stats = subjectStats[subject.id] ?? 
                          {'total': 0, 'attended': 0, 'percentage': 0.0};
                      
                      return Container(
                        margin: EdgeInsets.only(bottom: 15),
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
                        child: ListTile(
                          contentPadding: EdgeInsets.all(20),
                          leading: CircleAvatar(
                            backgroundColor: _getAttendanceColor(stats['percentage']),
                            child: Icon(
                              Icons.school,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            subject.name,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Teacher: ${subject.teacher}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                              Text(
                                'Schedule: ${subject.schedule}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${stats['percentage'].toStringAsFixed(1)}%',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: _getAttendanceColor(stats['percentage']),
                                ),
                              ),
                              Text(
                                '${stats['attended']}/${stats['total']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverallStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          size: 30,
          color: Colors.blue[600],
        ),
        SizedBox(height: 5),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  int _getSubjectsAbove75() {
    return subjectStats.values.where((stats) => stats['percentage'] >= 75).length;
  }

  int _getSubjectsBelow75() {
    return subjectStats.values.where((stats) => stats['percentage'] < 75).length;
  }
}
