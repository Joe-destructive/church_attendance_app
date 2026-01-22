import 'package:flutter/material.dart';
import '../ui/grade_selection_ui.dart';
import '../logic/grade_selection_logic.dart';
import 'total_data_screen.dart';

class GradeSelectionScreen extends StatefulWidget {
  final Function(String) onGradeSelected;
  
  const GradeSelectionScreen({
    super.key,
    required this.onGradeSelected,
  });

  @override
  _GradeSelectionScreenState createState() => _GradeSelectionScreenState();
}

class _GradeSelectionScreenState extends State<GradeSelectionScreen> {
  late GradeSelectionLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = GradeSelectionLogic();
    _logic.onStateChanged = _refreshUI;
    _logic.onGradeSelected = _handleGradeSelected;
    _logic.onViewDataRequested = _handleViewData;
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
    }
  }

  void _handleGradeSelected(String gradeFilter) {
    widget.onGradeSelected(gradeFilter);
  }

  void _handleViewData() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const TotalDataScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradeSelectionUI(
      selectedLevel: _logic.selectedLevel,
      selectedStage: _logic.selectedStage,
      levels: _logic.levels,
      stages: _logic.stages,
      onLevelSelected: _logic.selectLevel,
      onStageSelected: _logic.selectStage,
      onContinue: _logic.notifyGradeSelected,
      onViewData: _logic.notifyViewData,
    );
  }
}