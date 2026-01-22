import 'package:flutter/material.dart';
import '../ui/add_person_ui.dart';
import '../logic/add_person_logic.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class AddPersonScreen extends StatefulWidget {
  final Person? editPerson;
  
  const AddPersonScreen({super.key, this.editPerson});
   
  @override
  _AddPersonScreenState createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  late AddPersonLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = AddPersonLogic();
    _logic.onStateChanged = _refreshUI;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _logic.initialize(context, widget.editPerson);
  }

  void _refreshUI() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return AddPersonUI(
      nameController: _logic.nameController,
      phoneController: _logic.phoneController,
      anotherFatherNameController: _logic.anotherFatherNameController,
      anotherFatherPhoneController: _logic.anotherFatherPhoneController,
      birthDate: _logic.birthDate,
      selectedLevel: _logic.selectedLevel,
      selectedStage: _logic.selectedStage,
      selectedYear: _logic.selectedYear,
      selectedFather: _logic.selectedFather,
      showAnotherFields: _logic.showAnotherFields,
      isSaving: _logic.isSaving,
      isEditMode: widget.editPerson != null,
      onSelectDate: _logic.selectDate,
      onLevelChanged: _logic.setLevel,
      onStageChanged: _logic.setStage,
      onYearChanged: _logic.setYear,
      onFatherSelected: _logic.setFather,
      onAnotherFieldsToggled: _logic.setShowAnotherFields,
      onSave: _logic.savePerson,
    );
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }
}