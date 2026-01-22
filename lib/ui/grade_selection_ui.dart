import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class GradeSelectionUI extends StatelessWidget {
  final String selectedLevel;
  final String selectedStage;
  final List<String> levels;
  final Map<String, List<String>> stages;
  
  final Function(String) onLevelSelected;
  final Function(String) onStageSelected;
  final Function() onContinue;
  final Function() onViewData;
  
  const GradeSelectionUI({
    super.key,
    required this.selectedLevel,
    required this.selectedStage,
    required this.levels,
    required this.stages,
    required this.onLevelSelected,
    required this.onStageSelected,
    required this.onContinue,
    required this.onViewData,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('اختر الصف', 
          style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Level Selection
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المستوى',
                      style: GoogleFonts.tajawal(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: levels.map((level) {
                        final isSelected = selectedLevel == level;
                        return ChoiceChip(
                          label: Text(level, style: GoogleFonts.tajawal()),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              onLevelSelected(level);
                            }
                          },
                          selectedColor: Colors.blue[100],
                          backgroundColor: Colors.grey[200],
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.blue : Colors.black,
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Stage Selection (only for ابتدائي)
            if (selectedLevel == 'إبتدائي' && stages.containsKey(selectedLevel))
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المرحلة',
                        style: GoogleFonts.tajawal(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: stages[selectedLevel]!.map((stage) {
                          final isSelected = selectedStage == stage;
                          return ChoiceChip(
                            label: Text(stage, style: GoogleFonts.tajawal()),
                            selected: isSelected,
                            onSelected: (selected) {
                              if (selected) {
                                onStageSelected(stage);
                              }
                            },
                            selectedColor: Colors.orange[100],
                            backgroundColor: Colors.grey[200],
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.orange : Colors.black,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ),
            
            const Spacer(),
            
            // Continue Button
            ElevatedButton.icon(
              onPressed: selectedLevel.isEmpty ? null : onContinue,
              icon: const Icon(Icons.arrow_forward),
              label: Text(
                'استمرار',
                style: GoogleFonts.tajawal(fontSize: 16),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.blue,
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Or go to TotalDataScreen
            OutlinedButton.icon(
              onPressed: onViewData,
              icon: const Icon(Icons.table_chart),
              label: Text(
                'عرض البيانات أولاً',
                style: GoogleFonts.tajawal(),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}