import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../ui/total_data_ui.dart';
import '../logic/total_data_logic.dart';
import '../providers/attendance_provider.dart';
import 'group_attendance_screen.dart';

class TotalDataScreen extends StatefulWidget {
  const TotalDataScreen({super.key});

  @override
  _TotalDataScreenState createState() => _TotalDataScreenState();
}

class _TotalDataScreenState extends State<TotalDataScreen> {
  late TotalDataLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = TotalDataLogic();
    _logic.onStateChanged = _refreshUI;
    _logic.notifyGroupAttendance = _handleGroupAttendance;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context);
    // Apply initial filters
    _applyFilters();
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
      // Re-apply filters when state changes
      _applyFilters();
    }
  }

  void _applyFilters() {
    final provider = Provider.of<AttendanceProvider>(context, listen: false);
    _logic.applyFilters(provider.persons);
  }

  void _handleGroupAttendance(String gradeFilter, String week) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => GroupAttendanceScreen(
          gradeFilter: gradeFilter,
          week: week,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AttendanceProvider>(
      builder: (context, provider, child) {
        // Re-apply filters when provider data changes
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _logic.applyFilters(provider.persons);
        });
        
        return TotalDataUI(
          screenTitle: _logic.screenTitle,
          filteredPersons: _logic.filteredPersons,
          selectedLevel: _logic.selectedLevel,
          selectedStage: _logic.selectedStage,
          selectedWeek: _logic.selectedWeek,
          searchQuery: _logic.searchQuery,
          sortByName: _logic.sortByName,
          sortAscending: _logic.sortAscending,
          isLoading: provider.isLoading,
          isAdmin: _logic.isAdmin,
          currentService: _logic.currentService,
          canFilterByLevel: _logic.canFilterByLevel,
          canFilterByStage: _logic.canFilterByStage,
          levels: _logic.levels,
          stages: _logic.stages,
          serviceClassGradeFilter: _logic.serviceClassGradeFilter,
          onLevelChanged: _logic.setLevel,
          onStageChanged: _logic.setStage,
          onSearchChanged: _logic.setSearchQuery,
          onToggleSort: _logic.toggleSort,
          onToggleOrder: _logic.toggleOrder,
          onExport: _logic.exportToCSV,
          onGroupAttendance: _logic.navigateToGroupAttendance,
          onClearFilters: _logic.clearFilters,
          onSelectWeek: _logic.selectWeek,
        );
      },
    );
  }
}