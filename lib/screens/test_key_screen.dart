import 'package:flutter/material.dart';
import '../ui/test_key_ui.dart';
import '../logic/test_key_logic.dart';

class TestKeyScreen extends StatefulWidget {
  const TestKeyScreen({super.key});

  @override
  _TestKeyScreenState createState() => _TestKeyScreenState();
}

class _TestKeyScreenState extends State<TestKeyScreen> {
  late TestKeyLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = TestKeyLogic();
    _logic.onStateChanged = _refreshUI;
    _logic.notifyShowKeys = _showKeysDialog;
    _logic.notifyShowAllKeys = _showAllKeysDialog;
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

  void _showKeysDialog() {
    // This would show a dialog with keys
    // For now, we'll just log it
    print('Showing keys dialog');
  }

  void _showAllKeysDialog() {
    // This would show all keys dialog
    print('Showing all keys dialog');
  }

  @override
  Widget build(BuildContext context) {
    return TestKeyUI(
      currentCopticYear: _logic.currentCopticYear,
      is1Tout: _logic.is1ToutToday,
      isGenerating: _logic.isGenerating,
      message: _logic.message,
      emailAppOpened: _logic.emailAppOpened,
      generatedKeys: _logic.generatedKeys,
      adminKey: _logic.adminKey,
      onGenerateKeys: _logic.generateKeysNow,
      onShowKeys: _logic.showKeysDialog,
      onShowAllKeys: _logic.showAllKeysDialog,
    );
  }
}