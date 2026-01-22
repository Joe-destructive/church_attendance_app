import 'package:flutter/material.dart';
import '../ui/all_names_ui.dart';
import '../logic/all_names_logic.dart';
import 'add_person_screen.dart';
import 'profile_screen.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class AllNamesScreen extends StatefulWidget {
  const AllNamesScreen({super.key});

  @override
  _AllNamesScreenState createState() => _AllNamesScreenState();
}

class _AllNamesScreenState extends State<AllNamesScreen> {
  late AllNamesLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = AllNamesLogic();
    _logic.onStateChanged = _refreshUI;
    _logic.notifyNavigationNeeded = _handleNavigation;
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

  void _handleNavigation(NavigationType type, {Person? person}) {
    switch (type) {
      case NavigationType.addPerson:
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddPersonScreen()),
        );
        break;
      case NavigationType.profile:
        if (person != null) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => ProfileScreen(person: person)),
          );
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AllNamesUI(
      filteredPersons: _logic.filteredPersons,
      isLoading: _logic.isLoading,
      hasError: _logic.hasError,
      errorMessage: _logic.errorMessage,
      isAdmin: _logic.isAdmin,
      currentService: _logic.currentService,
      canAddPerson: _logic.canAddPerson,
      onRefresh: _logic.refresh,
      onAddPerson: _logic.navigateToAddPerson,
      onPersonTap: _logic.navigateToProfile,
      onRetry: _logic.refresh,
    );
  }
}