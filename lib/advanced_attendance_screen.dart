import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class AdvancedAttendanceScreen extends StatefulWidget {
  @override
  _AdvancedAttendanceScreenState createState() => _AdvancedAttendanceScreenState();
}

class _AdvancedAttendanceScreenState extends State<AdvancedAttendanceScreen> {
  bool _isMarking = false;
  bool _isLocationEnabled = false;
  bool _isSelfieEnabled = false;
  String? _selfiePath;
  String _locationStatus = 'Checking location...';
  bool _isWithinCampus = false;
  
  // Campus coordinates (example - replace with actual campus coordinates)
  static const double _campusLatitude = 40.7128;
  static const double _campusLongitude = -74.0060;
  static const double _campusRadius = 500.0; // 500 meters

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _checkLocationPermission();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isLocationEnabled = prefs.getBool('location_enabled') ?? true;
      _isSelfieEnabled = prefs.getBool('selfie_enabled') ?? false;
    });
  }

  Future<void> _checkLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      setState(() {
        _locationStatus = 'Location permission denied';
        _isWithinCampus = false;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        _campusLatitude,
        _campusLongitude,
      );

      setState(() {
        _isWithinCampus = distance <= _campusRadius;
        _locationStatus = _isWithinCampus 
            ? 'Within campus (${distance.toStringAsFixed(0)}m)'
            : 'Outside campus (${distance.toStringAsFixed(0)}m)';
      });
    } catch (e) {
      setState(() {
        _locationStatus = 'Location error: ${e.toString()}';
        _isWithinCampus = false;
      });
    }
  }

  Future<void> _takeSelfie() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,
    );

    if (pickedFile != null) {
      setState(() {
        _selfiePath = pickedFile.path;
      });
    }
  }

  Future<void> _markAttendance() async {
    setState(() {
      _isMarking = true;
    });

    try {
      // Validation checks
      if (_isLocationEnabled && !_isWithinCampus) {
        throw Exception('You must be within campus to mark attendance');
      }

      if (_isSelfieEnabled && _selfiePath == null) {
        throw Exception('Please take a selfie to mark attendance');
      }

      final now = DateTime.now();
      final today = DateFormat('yyyy-MM-dd').format(now);
      final time = DateFormat('HH:mm:ss').format(now);

      final prefs = await SharedPreferences.getInstance();
      
      // Check if attendance already marked today
      final historyString = prefs.getStringList('attendanceHistory') ?? [];
      for (final item in historyString) {
        if (item.startsWith(today)) {
          throw Exception('Attendance already marked for today!');
        }
      }

      // Mark attendance with additional data
      final attendanceData = '$today|$time|${_isWithinCampus ? 'on_campus' : 'off_campus'}|${_selfiePath ?? 'no_selfie'}';
      historyString.add(attendanceData);
      await prefs.setStringList('attendanceHistory', historyString);

      // Update stats
      int totalClasses = prefs.getInt('totalClasses') ?? 0;
      int attendedClasses = prefs.getInt('attendedClasses') ?? 0;
      
      totalClasses++;
      attendedClasses++;
      
      await prefs.setInt('totalClasses', totalClasses);
      await prefs.setInt('attendedClasses', attendedClasses);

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

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 10),
              Text(e.toString()),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Smart Attendance',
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
                // Settings Card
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
                        'Attendance Settings',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 15),
                      _buildSettingToggle(
                        '📍 Location Verification',
                        _isLocationEnabled,
                        (value) async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('location_enabled', value);
                          setState(() {
                            _isLocationEnabled = value;
                          });
                          if (value) _checkLocationPermission();
                        },
                      ),
                      _buildSettingToggle(
                        '📷 Selfie Verification',
                        _isSelfieEnabled,
                        (value) async {
                          final prefs = await SharedPreferences.getInstance();
                          await prefs.setBool('selfie_enabled', value);
                          setState(() {
                            _isSelfieEnabled = value;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 20),

                // Location Status
                if (_isLocationEnabled) ...[
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: _isWithinCampus ? Colors.green[100] : Colors.red[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isWithinCampus ? Icons.location_on : Icons.location_off,
                          color: _isWithinCampus ? Colors.green : Colors.red,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _locationStatus,
                            style: GoogleFonts.poppins(
                              color: _isWithinCampus ? Colors.green[800] : Colors.red[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (!_isWithinCampus)
                          IconButton(
                            icon: Icon(Icons.refresh),
                            onPressed: _getCurrentLocation,
                          ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                ],

                // Selfie Section
                if (_isSelfieEnabled) ...[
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
                          'Take Selfie',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 15),
                        if (_selfiePath != null)
                          Container(
                            height: 150,
                            width: 150,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              image: DecorationImage(
                                image: FileImage(File(_selfiePath!)),
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        else
                          Container(
                            height: 150,
                            width: 150,
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              size: 50,
                              color: Colors.grey[400],
                            ),
                          ),
                        SizedBox(height: 15),
                        ElevatedButton.icon(
                          onPressed: _takeSelfie,
                          icon: Icon(Icons.camera_alt),
                          label: Text('Take Selfie'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[600],
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                ],

                // Mark Attendance Button
                Expanded(
                  child: Center(
                    child: Container(
                      width: double.infinity,
                      height: 80,
                      child: ElevatedButton(
                        onPressed: (_isLocationEnabled && !_isWithinCampus) || 
                                (_isSelfieEnabled && _selfiePath == null) ||
                                _isMarking ? null : _markAttendance,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _canMarkAttendance() ? Colors.green : Colors.grey,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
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
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.fingerprint, size: 30),
                                  SizedBox(width: 10),
                                  Text(
                                    'Mark Attendance',
                                    style: GoogleFonts.poppins(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),

                // Status Messages
                if (!_canMarkAttendance())
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _getWarningMessage(),
                            style: GoogleFonts.poppins(
                              color: Colors.red[800],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingToggle(String title, bool value, Function(bool) onChanged) {
    return SwitchListTile(
      title: Text(
        title,
        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
      ),
      value: value,
      onChanged: onChanged,
      activeColor: Colors.blue[600],
    );
  }

  bool _canMarkAttendance() {
    if (_isLocationEnabled && !_isWithinCampus) return false;
    if (_isSelfieEnabled && _selfiePath == null) return false;
    return true;
  }

  String _getWarningMessage() {
    if (_isLocationEnabled && !_isWithinCampus) {
      return 'You must be within campus to mark attendance';
    }
    if (_isSelfieEnabled && _selfiePath == null) {
      return 'Please take a selfie to mark attendance';
    }
    return 'Cannot mark attendance';
  }
}
