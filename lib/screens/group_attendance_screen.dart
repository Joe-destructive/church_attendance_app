import 'package:flutter/material.dart';
import '../ui/group_attendance_ui.dart';
import '../logic/group_attendance_logic.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class GroupAttendanceScreen extends StatefulWidget {
  final String gradeFilter;
  final String week;

  const GroupAttendanceScreen({
    super.key,
    required this.gradeFilter,
    required this.week,
  });

  @override
  _GroupAttendanceScreenState createState() => _GroupAttendanceScreenState();
}

class _GroupAttendanceScreenState extends State<GroupAttendanceScreen> {
  late GroupAttendanceLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = GroupAttendanceLogic(
      gradeFilter: widget.gradeFilter,
      week: widget.week,
    );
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
    return GroupAttendanceUI(
      displayTitle: _logic.displayTitle,
      week: widget.week,
      students: _logic.students,
      attendanceData: _logic.attendanceData,
      isLoading: _logic.isLoading,
      isSaving: _logic.isSaving,
      onAttendanceToggled: _logic.toggleAttendance,
      onToggleAllForActivity: _logic.toggleAllForActivity,
      onSave: _logic.saveAttendance,
      onBack: _logic.navigateBack,
    );
  }
}