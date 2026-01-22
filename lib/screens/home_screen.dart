import 'package:flutter/material.dart';
import '../ui/home_ui.dart';
import '../logic/home_logic.dart';
import 'all_names_screen.dart';
import 'total_data_screen.dart';
import 'group_attendance_screen.dart';
import 'grade_selection_screen.dart';
import 'add_person_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late HomeLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = HomeLogic();
    _logic.onAllNamesPressed = _navigateToAllNames;
    _logic.onGroupAttendancePressed = _navigateToGroupAttendance;
    _logic.onGroupDataPressed = _navigateToGroupData;
    _logic.onAddPersonPressed = _navigateToAddPerson;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context);
  }

  void _navigateToAllNames() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AllNamesScreen()),
    );
  }

  void _navigateToGroupAttendance() {
    if (_logic.isAdmin) {
      // Admin goes through grade selection
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GradeSelectionScreen(
            onGradeSelected: (gradeFilter) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => GroupAttendanceScreen(
                    gradeFilter: gradeFilter,
                    week: _logic.getCurrentWeek(),
                  ),
                ),
              );
            },
          ),
        ),
      );
    } else if (_logic.serviceClassGradeFilter != null) {
      // Service leader goes directly to their service
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => GroupAttendanceScreen(
            gradeFilter: _logic.serviceClassGradeFilter!,
            week: _logic.getCurrentWeek(),
          ),
        ),
      );
    }
  }

  void _navigateToGroupData() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TotalDataScreen()),
    );
  }

  void _navigateToAddPerson() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddPersonScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return HomeUI(
      currentService: _logic.currentService,
      isAdmin: _logic.isAdmin,
      canAccessGroupAttendance: _logic.canAccessGroupAttendance,
      serviceClassGradeFilter: _logic.serviceClassGradeFilter,
      onLogout: _logic.logout,
      onAllNames: _logic.notifyAllNames,
      onGroupAttendance: _logic.notifyGroupAttendance,
      onGroupData: _logic.notifyGroupData,
      onAddPerson: _logic.notifyAddPerson,
    );
  }
}