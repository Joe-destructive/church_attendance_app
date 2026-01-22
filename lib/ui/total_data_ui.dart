import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/person.dart';

class TotalDataUI extends StatelessWidget {
  final String screenTitle;
  final List<Person> filteredPersons;
  final String selectedLevel;
  final String selectedStage;
  final String selectedWeek;
  final String searchQuery;
  final bool sortByName;
  final bool sortAscending;
  final bool isLoading;
  final bool isAdmin;
  final String currentService;
  final bool canFilterByLevel;
  final bool canFilterByStage;
  final List<String> levels;
  final List<String> stages;
  final String? serviceClassGradeFilter;
  
  final Function(String?) onLevelChanged;
  final Function(String?) onStageChanged;
  final Function(String) onSearchChanged;
  final Function() onToggleSort;
  final Function() onToggleOrder;
  final Function() onExport;
  final Function() onGroupAttendance;
  final Function() onClearFilters;
  final Function() onSelectWeek;  // Keep this
  
  const TotalDataUI({
    super.key,
    required this.screenTitle,
    required this.filteredPersons,
    required this.selectedLevel,
    required this.selectedStage,
    required this.selectedWeek,
    required this.searchQuery,
    required this.sortByName,
    required this.sortAscending,
    required this.isLoading,
    required this.isAdmin,
    required this.currentService,
    required this.canFilterByLevel,
    required this.canFilterByStage,
    required this.levels,
    required this.stages,
    required this.serviceClassGradeFilter,
    required this.onLevelChanged,
    required this.onStageChanged,
    required this.onSearchChanged,
    required this.onToggleSort,
    required this.onToggleOrder,
    required this.onExport,
    required this.onGroupAttendance,
    required this.onClearFilters,
    required this.onSelectWeek,  // Keep this
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          screenTitle,
          style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // FILTER CONTROLS
          if (canFilterByLevel || canFilterByStage)
            Card(
              margin: const EdgeInsets.all(8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    if (canFilterByLevel)
                      DropdownButtonFormField<String>(
                        value: selectedLevel.isNotEmpty ? selectedLevel : null,
                        decoration: InputDecoration(
                          labelText: 'اختر المستوى',
                          border: const OutlineInputBorder(),
                          labelStyle: GoogleFonts.tajawal(),
                        ),
                        items: levels.map((level) {
                          return DropdownMenuItem(
                            value: level,
                            child: Text(level, style: GoogleFonts.tajawal()),
                          );
                        }).toList(),
                        onChanged: onLevelChanged,
                      ),
                    
                    if (canFilterByStage && selectedLevel == 'إبتدائي')
                      const SizedBox(height: 12),
                    
                    if (canFilterByStage && selectedLevel == 'إبتدائي')
                      DropdownButtonFormField<String>(
                        value: selectedStage.isNotEmpty ? selectedStage : null,
                        decoration: InputDecoration(
                          labelText: 'اختر المرحلة',
                          border: const OutlineInputBorder(),
                          labelStyle: GoogleFonts.tajawal(),
                        ),
                        items: stages.map((stage) {
                          return DropdownMenuItem(
                            value: stage,
                            child: Text(stage, style: GoogleFonts.tajawal()),
                          );
                        }).toList(),
                        onChanged: onStageChanged,
                      ),
                    
                    const SizedBox(height: 12),
                    
                    // Week Selector Button
                    ElevatedButton.icon(
                      onPressed: onSelectWeek,
                      icon: const Icon(Icons.calendar_month, size: 20),
                      label: Text(
                        'الأسبوع: $selectedWeek',
                        style: GoogleFonts.tajawal(fontSize: 12),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue[50],
                        foregroundColor: Colors.blue[800],
                        minimumSize: const Size(double.infinity, 40),
                      ),
                    ),
                    
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: InputDecoration(
                              hintText: 'بحث بالاسم أو الهاتف',
                              border: const OutlineInputBorder(),
                              prefixIcon: const Icon(Icons.search),
                              hintStyle: GoogleFonts.tajawal(),
                            ),
                            onChanged: onSearchChanged,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 12),
                    
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onToggleSort,
                            icon: Icon(sortByName ? Icons.sort_by_alpha : Icons.date_range, size: 20),
                            label: Text(sortByName ? 'الاسم' : 'التاريخ', 
                              style: GoogleFonts.tajawal(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: onToggleOrder,
                            icon: Icon(sortAscending ? Icons.arrow_upward : Icons.arrow_downward, size: 20),
                            label: Text(sortAscending ? 'تصاعدي' : 'تنازلي', 
                              style: GoogleFonts.tajawal(fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: filteredPersons.isNotEmpty ? onExport : null,
                          icon: const Icon(Icons.download, size: 20),
                          label: Text('تصدير', style: GoogleFonts.tajawal(fontSize: 12)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ],
                    ),

                    // Group Attendance Button
                    if ((isAdmin && selectedLevel.isNotEmpty) || 
                        (!isAdmin && currentService.isNotEmpty))
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: ElevatedButton.icon(
                          onPressed: onGroupAttendance,
                          icon: const Icon(Icons.assignment_turned_in),
                          label: Text(
                            'تسجيل حضور المجموعة',
                            style: GoogleFonts.tajawal(),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            minimumSize: const Size(double.infinity, 48),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          
          // COUNT & CLEAR FILTERS
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'عدد الطلاب: ${filteredPersons.length}',
                  style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
                ),
                if (selectedLevel.isNotEmpty || searchQuery.isNotEmpty)
                  TextButton(
                    onPressed: onClearFilters,
                    child: Text('مسح الفلتر', 
                      style: GoogleFonts.tajawal(color: Colors.red, fontSize: 12)),
                  ),
              ],
            ),
          ),
          
          // DATA TABLE
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredPersons.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.search_off, size: 80, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              selectedLevel.isEmpty
                                  ? 'اختر مستوى لعرض الطلاب'
                                  : 'لا يوجد طلاب في هذا المستوى',
                              style: GoogleFonts.tajawal(fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: [
                              const DataColumn(label: Text('الاسم', style: TextStyle(fontWeight: FontWeight.bold))),
                              const DataColumn(label: Text('العمر', style: TextStyle(fontWeight: FontWeight.bold))),
                              const DataColumn(label: Text('الصف', style: TextStyle(fontWeight: FontWeight.bold))),
                              const DataColumn(label: Text('رقم الموبايل', style: TextStyle(fontWeight: FontWeight.bold))),
                              const DataColumn(label: Text('أب الاعتراف', style: TextStyle(fontWeight: FontWeight.bold))),
                            ],
                            rows: filteredPersons.map((person) {
                              return DataRow(
                                cells: [
                                  DataCell(Text(person.name, style: GoogleFonts.tajawal())),
                                  DataCell(Text('${person.age}', style: GoogleFonts.tajawal())),
                                  DataCell(Text(person.classYear, style: GoogleFonts.tajawal())),
                                  DataCell(Text(person.phone, style: GoogleFonts.tajawal())),
                                  DataCell(Text(person.fatherConfession, style: GoogleFonts.tajawal())),
                                ],
                              );
                            }).toList(),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}