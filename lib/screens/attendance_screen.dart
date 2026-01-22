import 'package:flutter/material.dart';
import '../ui/attendance_ui.dart';
import '../logic/attendance_logic.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class AttendanceScreen extends StatefulWidget {
  final Person person;
  
  const AttendanceScreen({super.key, required this.person});
  
  @override
  _AttendanceScreenState createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late AttendanceLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = AttendanceLogic(person: widget.person);
    _logic.onStateChanged = _refreshUI;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context);
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AttendanceUI(
      personName: widget.person.name,
      selectedWeek: _logic.selectedWeek,
      activities: _logic.activities,
      isSaving: _logic.isSaving,
      onSelectWeek: _logic.selectWeek,
      onActivityChanged: _logic.toggleActivity,
      onSave: _logic.saveAttendance,
    );
  }
}