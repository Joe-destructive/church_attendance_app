import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/father_confession.dart';  // ADD THESE IMPORTS
import '../models/class_hierarchy.dart' as class_hierarchy;

class AddPersonUI extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController anotherFatherNameController;
  final TextEditingController anotherFatherPhoneController;
  final DateTime birthDate;
  final String selectedLevel;
  final String selectedStage;
  final String selectedYear;
  final String selectedFather;
  final bool showAnotherFields;
  final bool isSaving;
  final bool isEditMode;
  
  final Function() onSelectDate;
  final Function(String) onLevelChanged;
  final Function(String) onStageChanged;
  final Function(String) onYearChanged;
  final Function(String) onFatherSelected;
  final Function(bool) onAnotherFieldsToggled;
  final Function() onSave;
  
  const AddPersonUI({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.anotherFatherNameController,
    required this.anotherFatherPhoneController,
    required this.birthDate,
    required this.selectedLevel,
    required this.selectedStage,
    required this.selectedYear,
    required this.selectedFather,
    required this.showAnotherFields,
    required this.isSaving,
    required this.isEditMode,
    required this.onSelectDate,
    required this.onLevelChanged,
    required this.onStageChanged,
    required this.onYearChanged,
    required this.onFatherSelected,
    required this.onAnotherFieldsToggled,
    required this.onSave,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditMode ? 'تعديل بيانات' : 'إضافة شخص جديد',
          style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildTextField(
                  controller: nameController,
                  label: 'الاسم *',
                  icon: Icons.person,
                  validator: (value) => value!.isEmpty ? 'الرجاء إدخال الاسم' : null,
                ),
                const SizedBox(height: 16),
                _buildDateField(context),
                const SizedBox(height: 16),
                _buildTextField(
                  controller: phoneController,
                  label: 'رقم الموبايل *',
                  icon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) => value!.isEmpty ? 'الرجاء إدخال رقم الموبايل' : null,
                ),
                const SizedBox(height: 16),
                _buildFatherConfessionField(),
                const SizedBox(height: 16),
                _buildClassSelection(),
                const SizedBox(height: 32),
                isSaving
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: onSave,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          backgroundColor: isEditMode ? Colors.orange : Colors.blue,
                        ),
                        child: Text(
                          isEditMode ? 'تحديث' : 'إضافة',
                          style: GoogleFonts.tajawal(fontSize: 18),
                        ),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        prefixIcon: Icon(icon),
        labelStyle: GoogleFonts.tajawal(),
      ),
      keyboardType: keyboardType,
      validator: validator,
      textInputAction: TextInputAction.next,
      style: GoogleFonts.tajawal(),
      enabled: enabled,
    );
  }
  
  Widget _buildDateField(BuildContext context) {
    return InkWell(
      onTap: onSelectDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'تاريخ الميلاد *',
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          prefixIcon: const Icon(Icons.calendar_today),
          labelStyle: GoogleFonts.tajawal(),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('yyyy-MM-dd').format(birthDate),
                  style: GoogleFonts.tajawal(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(
                  'العمر: ${_calculateAge()} سنة',
                  style: GoogleFonts.tajawal(fontSize: 12, color: Colors.blue),
                ),
              ],
            ),
            const Icon(Icons.arrow_drop_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }
  
  Widget _buildFatherConfessionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'أب الاعتراف *',
          style: GoogleFonts.tajawal(fontSize: 16, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: FatherConfession.predefinedFathers.map((father) {
            final isSelected = selectedFather == father;
            return ChoiceChip(
              label: Text(father, style: GoogleFonts.tajawal()),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) {
                  onFatherSelected(father);
                  if (FatherConfession.isAnother(father)) {
                    onAnotherFieldsToggled(true);
                  } else {
                    onAnotherFieldsToggled(false);
                  }
                } else {
                  onFatherSelected('');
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
        const SizedBox(height: 16),
        if (showAnotherFields) ...[
          _buildTextField(
            controller: anotherFatherNameController,
            label: 'اسم أب الاعتراف *',
            icon: Icons.person_add,
            validator: (value) => value!.isEmpty ? 'الرجاء إدخال الاسم' : null,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: anotherFatherPhoneController,
            label: 'رقم هاتف أب الاعتراف',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
          ),
        ],
      ],
    );
  }
  
  Widget _buildClassSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الصف *',
          style: GoogleFonts.tajawal(fontSize: 16, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        
        // Level Selection
        DropdownButtonFormField<String>(
          value: selectedLevel.isNotEmpty ? selectedLevel : null,
          decoration: InputDecoration(
            labelText: 'المستوى',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            prefixIcon: const Icon(Icons.school),
            labelStyle: GoogleFonts.tajawal(),
          ),
          items: class_hierarchy.ClassHierarchy.levels.map((level) {
            return DropdownMenuItem(
              value: level,
              child: Text(level, style: GoogleFonts.tajawal()),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) onLevelChanged(value);
          },
          validator: (value) => value == null ? 'الرجاء اختيار المستوى' : null,
        ),
        
        const SizedBox(height: 16),
        
        // Stage Selection (only for ابتدائي)
        if (selectedLevel == 'إبتدائي' && class_hierarchy.ClassHierarchy.getStages(selectedLevel).isNotEmpty)
          DropdownButtonFormField<String>(
            value: selectedStage.isNotEmpty ? selectedStage : null,
            decoration: InputDecoration(
              labelText: 'المرحلة',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.category),
              labelStyle: GoogleFonts.tajawal(),
            ),
            items: class_hierarchy.ClassHierarchy.getStages(selectedLevel).map((stage) {
              return DropdownMenuItem(
                value: stage,
                child: Text(stage, style: GoogleFonts.tajawal()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) onStageChanged(value);
            },
            validator: (value) => value == null ? 'الرجاء اختيار المرحلة' : null,
          ),
        
        if (selectedLevel.isNotEmpty && (selectedStage.isNotEmpty || selectedLevel != 'إبتدائي'))
          const SizedBox(height: 16),
        
        // Year Selection
        if (selectedLevel.isNotEmpty && (selectedStage.isNotEmpty || selectedLevel != 'إبتدائي'))
          DropdownButtonFormField<String>(
            value: selectedYear.isNotEmpty ? selectedYear : null,
            decoration: InputDecoration(
              labelText: 'السنة',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              prefixIcon: const Icon(Icons.class_),
              labelStyle: GoogleFonts.tajawal(),
            ),
            items: class_hierarchy.ClassHierarchy.getYears(selectedLevel, selectedStage).map((year) {
              return DropdownMenuItem(
                value: year,
                child: Text(year, style: GoogleFonts.tajawal()),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) onYearChanged(value);
            },
            validator: (value) => value == null ? 'الرجاء اختيار السنة' : null,
          ),
        
        if (selectedLevel.isNotEmpty && selectedYear.isNotEmpty)
          const SizedBox(height: 16),
        
        if (selectedLevel.isNotEmpty && selectedYear.isNotEmpty)
          Card(
            color: Colors.green[50],
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _getClassDisplayText(),
                      style: GoogleFonts.tajawal(fontSize: 16, color: Colors.green[800]),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
  
  String _calculateAge() {
    final now = DateTime.now();
    return (now.year - birthDate.year - 
      (now.month > birthDate.month || 
      (now.month == birthDate.month && now.day >= birthDate.day) ? 0 : 1)).toString();
  }
  
  String _getClassDisplayText() {
    if (selectedStage.isEmpty) {
      return '$selectedLevel - $selectedYear';
    }
    return '$selectedLevel - $selectedStage - $selectedYear';
  }
}