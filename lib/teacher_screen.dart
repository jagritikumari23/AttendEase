import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TeacherScreen extends StatefulWidget {
  @override
  _TeacherScreenState createState() => _TeacherScreenState();
}

class _TeacherScreenState extends State<TeacherScreen> {
  String selectedSubject = 'math';
  List<String> students = [];
  Map<String, bool> attendanceStatus = {};
  bool _isMarking = false;

  final Map<String, String> subjectNames = {
    'math': 'Mathematics',
    'physics': 'Physics',
    'chemistry': 'Chemistry',
    'computer': 'Computer Science',
    'english': 'English',
  };

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    // In real app, this would come from backend
    setState(() {
      students = [
        'Alice Johnson',
        'Bob Smith',
        'Charlie Brown',
        'Diana Prince',
        'Edward Norton',
        'Fiona Green',
        'George Wilson',
        'Hannah Montana',
        'Ian McKellen',
        'Julia Roberts',
      ];
      
      // Initialize all as not present
      for (final student in students) {
        attendanceStatus[student] = false;
      }
    });
  }

  Future<void> _markAttendance() async {
    setState(() {
      _isMarking = true;
    });

    try {
      final now = DateTime.now();
      final today = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      
      final prefs = await SharedPreferences.getInstance();
      
      // Save attendance for this subject
      for (final entry in attendanceStatus.entries) {
        if (entry.value) {
          // Mark as present
          final key = '${selectedSubject}_${today}_${entry.key.replaceAll(' ', '_')}';
          await prefs.setBool(key, true);
        }
      }

      // Update subject stats
      int total = prefs.getInt('${selectedSubject}_total') ?? 0;
      int attended = prefs.getInt('${selectedSubject}_attended') ?? 0;
      
      total++;
      attended += attendanceStatus.values.where((present) => present).length;
      
      await prefs.setInt('${selectedSubject}_total', total);
      await prefs.setInt('${selectedSubject}_attended', attended);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 10),
              Text('Attendance marked successfully!'),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );

      // Reset for next class
      setState(() {
        for (final student in students) {
          attendanceStatus[student] = false;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 10),
              Text('Error marking attendance'),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isMarking = false;
      });
    }
  }

  void _toggleAttendance(String student) {
    setState(() {
      attendanceStatus[student] = !attendanceStatus[student]!;
    });
  }

  void _selectAll() {
    setState(() {
      for (final student in students) {
        attendanceStatus[student] = true;
      }
    });
  }

  void _deselectAll() {
    setState(() {
      for (final student in students) {
        attendanceStatus[student] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final presentCount = attendanceStatus.values.where((present) => present).length;
    final totalCount = students.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Teacher Panel',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.purple[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.purple[600]!, Colors.purple[50]!],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Subject Selector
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Subject',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 10),
                      DropdownButtonFormField<String>(
                        value: selectedSubject,
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        items: subjectNames.entries.map((entry) {
                          return DropdownMenuItem(
                            value: entry.key,
                            child: Text(entry.value),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedSubject = value!;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),

                // Stats Card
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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('Total', totalCount.toString(), Icons.people),
                      _buildStatItem('Present', presentCount.toString(), Icons.check_circle),
                      _buildStatItem('Absent', (totalCount - presentCount).toString(), Icons.cancel),
                    ],
                  ),
                ),
                SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _selectAll,
                        icon: Icon(Icons.select_all),
                        label: Text('Select All'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _deselectAll,
                        icon: Icon(Icons.deselect),
                        label: Text('Deselect All'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),

                // Student List
                Expanded(
                  child: Container(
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
                    child: ListView.builder(
                      padding: EdgeInsets.all(10),
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final student = students[index];
                        final isPresent = attendanceStatus[student] ?? false;

                        return Card(
                          margin: EdgeInsets.symmetric(vertical: 5),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isPresent ? Colors.green : Colors.grey,
                              child: Icon(
                                isPresent ? Icons.check : Icons.person,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(
                              student,
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            trailing: Switch(
                              value: isPresent,
                              onChanged: (_) => _toggleAttendance(student),
                              activeColor: Colors.green,
                            ),
                            tileColor: isPresent ? Colors.green[50] : Colors.transparent,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(height: 20),

                // Mark Attendance Button
                Container(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isMarking ? null : _markAttendance,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple[600],
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 5,
                    ),
                    child: _isMarking
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              ),
                              SizedBox(width: 15),
                              Text(
                                'Marking...',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.how_to_reg),
                              SizedBox(width: 10),
                              Text(
                                'Mark Attendance',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          size: 30,
          color: Colors.purple[600],
        ),
        SizedBox(height: 5),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 24,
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
        ),
      ],
    );
  }
}
