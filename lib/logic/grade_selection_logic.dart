import 'package:flutter/material.dart';
import '../models/class_hierarchy.dart' as class_hierarchy;

class GradeSelectionLogic {
  String selectedLevel = '';
  String selectedStage = '';
  
  List<String> get levels => class_hierarchy.ClassHierarchy.levels;
  
  Map<String, List<String>> get stages {
    return {selectedLevel: class_hierarchy.ClassHierarchy.getStages(selectedLevel)};
  }
  
  void selectLevel(String level) {
    selectedLevel = level;
    selectedStage = '';
    notifyStateChanged();
  }
  
  void selectStage(String stage) {
    selectedStage = stage;
    notifyStateChanged();
  }
  
  String get gradeFilter {
    if (selectedStage.isEmpty) {
      return selectedLevel;
    }
    return '$selectedLevel|$selectedStage';
  }
  
  bool get canContinue => selectedLevel.isNotEmpty;
  
  // Callbacks
  Function()? onStateChanged;
  Function(String)? onGradeSelected;
  Function()? onViewDataRequested;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
  
  void notifyGradeSelected() {
    onGradeSelected?.call(gradeFilter);
  }
  
  void notifyViewData() {
    onViewDataRequested?.call();
  }
}