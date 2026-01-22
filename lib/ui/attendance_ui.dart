import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class AttendanceUI extends StatelessWidget {
  final String personName;
  final String selectedWeek;
  final Map<String, bool> activities;
  final bool isSaving;
  
  final Function() onSelectWeek;
  final Function(String, bool) onActivityChanged;
  final Function() onSave;
  
  const AttendanceUI({
    super.key,
    required this.personName,
    required this.selectedWeek,
    required this.activities,
    required this.isSaving,
    required this.onSelectWeek,
    required this.onActivityChanged,
    required this.onSave,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('تسجيل حضور $personName', 
          style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildWeekSelector(),
            const SizedBox(height: 20),
            Expanded(child: _buildActivitiesList()),
            const SizedBox(height: 20),
            _buildSaveButton(),
          ],
        ),
      ),
    );
  }
  
  Widget _buildWeekSelector() {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'الأسبوع: $selectedWeek',
              style: GoogleFonts.tajawal(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: onSelectWeek,
              icon: const Icon(Icons.calendar_month),
              label: Text('تغيير الأسبوع', 
                style: GoogleFonts.tajawal()),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildActivitiesList() {
    return ListView(
      children: activities.keys.map((activity) {
        final icon = activity == 'القداس' ? Icons.church :
                    activity == 'الشموسية' ? Icons.lightbulb_outline :
                    Icons.school;
        final color = activity == 'القداس' ? Colors.blue :
                     activity == 'الشموسية' ? Colors.orange :
                     Colors.green;
        
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: SwitchListTile(
            title: Text(
              activity,
              style: GoogleFonts.tajawal(
                fontSize: 18,
                color: color,
              ),
            ),
            secondary: Icon(icon, color: color),
            value: activities[activity] ?? false,
            onChanged: (value) => onActivityChanged(activity, value),
            activeColor: color,
          ),
        );
      }).toList(),
    );
  }
  
  Widget _buildSaveButton() {
    return isSaving
        ? const CircularProgressIndicator()
        : ElevatedButton(
            onPressed: onSave,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 56),
              backgroundColor: Colors.blue,
            ),
            child: Text(
              'حفظ الحضور',
              style: GoogleFonts.tajawal(fontSize: 18),
            ),
          );
  }
}