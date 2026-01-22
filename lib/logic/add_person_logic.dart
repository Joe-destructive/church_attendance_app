import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/person.dart';
import '../models/class_hierarchy.dart' as class_hierarchy;
import '../models/father_confession.dart';
import '../providers/attendance_provider.dart';

class AddPersonLogic {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController anotherFatherNameController = TextEditingController();
  final TextEditingController anotherFatherPhoneController = TextEditingController();
  
  DateTime birthDate = DateTime.now().subtract(Duration(days: 365 * 10));
  bool isSaving = false;
  
  String selectedLevel = '';
  String selectedStage = '';
  String selectedYear = '';
  String selectedFather = '';
  bool showAnotherFields = false;
  
  Person? editPerson;
  BuildContext? _context;
  
  void initialize(BuildContext context, Person? editingPerson) {
    _context = context;
    editPerson = editingPerson;
    
    if (editPerson != null) {
      nameController.text = editPerson!.name;
      birthDate = editPerson!.birthDate;
      phoneController.text = editPerson!.phone;
      selectedFather = editPerson!.fatherConfession;
      
      final classParts = editPerson!.classParts;
      if (classParts.length >= 2) {
        selectedLevel = classParts[0];
        selectedStage = classParts.length > 2 ? classParts[1] : '';
        selectedYear = classParts.last;
      }
      
      if (FatherConfession.isAnother(selectedFather)) {
        showAnotherFields = true;
        anotherFatherNameController.text = editPerson!.fatherConfession;
        anotherFatherPhoneController.text = editPerson!.fatherConfessionPhone;
      }
    }
  }
  
  Future<void> selectDate() async {
    if (_context == null) return;
    
    final DateTime? picked = await showDatePicker(
      context: _context!,
      initialDate: birthDate,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: Colors.blue),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null && picked != birthDate) {
      birthDate = picked;
      notifyStateChanged();
    }
  }
  
  void setLevel(String level) {
    selectedLevel = level;
    selectedStage = '';
    selectedYear = '';
    notifyStateChanged();
  }
  
  void setStage(String stage) {
    selectedStage = stage;
    selectedYear = '';
    notifyStateChanged();
  }
  
  void setYear(String year) {
    selectedYear = year;
    notifyStateChanged();
  }
  
  void setFather(String father) {
    selectedFather = father;
    notifyStateChanged();
  }
  
  void setShowAnotherFields(bool show) {
    showAnotherFields = show;
    if (!show) {
      anotherFatherNameController.clear();
      anotherFatherPhoneController.clear();
    }
    notifyStateChanged();
  }
  
  Future<void> savePerson() async {
    if (_context == null || !formKey.currentState!.validate()) return;
    
    if (selectedLevel.isEmpty || selectedYear.isEmpty) {
      showError('الرجاء اختيار الصف بالكامل');
      return;
    }
    
    if (selectedFather.isEmpty) {
      showError('الرجاء اختيار أب الاعتراف');
      return;
    }
    
    if (showAnotherFields && anotherFatherNameController.text.isEmpty) {
      showError('الرجاء إدخال اسم أب الاعتراف');
      return;
    }
    
    isSaving = true;
    notifyStateChanged();
    
    try {
      final String fatherName = showAnotherFields 
          ? anotherFatherNameController.text 
          : selectedFather;
      
      final String fatherPhone = showAnotherFields 
          ? anotherFatherPhoneController.text 
          : '';
      
      final String classGrade = class_hierarchy.ClassHierarchy.buildClassString(
        selectedLevel, 
        selectedStage, 
        selectedYear
      );
      
      final person = Person(
        id: editPerson?.id ?? '',
        name: nameController.text,
        birthDate: birthDate,
        phone: phoneController.text,
        fatherConfession: fatherName,
        fatherConfessionPhone: fatherPhone,
        classGrade: classGrade,
        attendance: editPerson?.attendance ?? {},
        createdAt: editPerson?.createdAt ?? DateTime.now(),
      );
      
      if (editPerson != null) {
        await Provider.of<AttendanceProvider>(_context!, listen: false)
            .updatePerson(editPerson!.id, person);
      } else {
        await Provider.of<AttendanceProvider>(_context!, listen: false)
            .addPerson(person);
      }
      
      Navigator.pop(_context!);
      showSuccess(editPerson != null 
          ? 'تم تحديث ${person.name} بنجاح'
          : 'تمت إضافة ${person.name} بنجاح');
    } catch (error) {
      showError('حدث خطأ: $error');
    } finally {
      isSaving = false;
      notifyStateChanged();
    }
  }
  
  void showError(String message) {
    if (_context == null) return;
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal')),
        backgroundColor: Colors.red,
      ),
    );
  }
  
  void showSuccess(String message) {
    if (_context == null) return;
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Tajawal')),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    anotherFatherNameController.dispose();
    anotherFatherPhoneController.dispose();
  }
  
  // Callback for state changes (to be implemented by screen)
  Function()? onStateChanged;
  
  void notifyStateChanged() {
    onStateChanged?.call();
  }
}