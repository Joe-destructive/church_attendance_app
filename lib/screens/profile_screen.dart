import 'package:flutter/material.dart';
import '../ui/profile_ui.dart';
import '../logic/profile_logic.dart';
import '../models/person.dart';
import 'add_person_screen.dart';
import 'attendance_screen.dart';

class ProfileScreen extends StatefulWidget {
  final Person person;
  
  const ProfileScreen({super.key, required this.person});
  
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late ProfileLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = ProfileLogic(person: widget.person);
    _logic.notifyEditRequested = _handleEditRequest;
    _logic.notifyAttendanceRequested = _handleAttendanceRequest;
    _logic.notifyDeleteSuccess = _handleDeleteSuccess;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context);
  }

  void _handleEditRequest(Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPersonScreen(editPerson: person),
      ),
    );
  }

  void _handleAttendanceRequest(Person person) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AttendanceScreen(person: person),
      ),
    );
  }

  void _handleDeleteSuccess() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ProfileUI(
      person: widget.person,
      percentages: _logic.percentages,
      overallAttendance: _logic.overallAttendance,
      onEdit: () => _logic.navigateToEdit(),
      onAttendance: () => _logic.navigateToAttendance(),
      onDelete: _logic.showDeleteDialog,
    );
  }
}