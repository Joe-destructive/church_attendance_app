import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class GroupAttendanceUI extends StatelessWidget {
  final String displayTitle;
  final String week;
  final List<Person> students;
  final Map<String, Map<String, bool>> attendanceData;
  final bool isLoading;
  final bool isSaving;
  
  final Function(String, String, bool) onAttendanceToggled;
  final Function(String, bool) onToggleAllForActivity;
  final Function() onSave;
  final Function() onBack;
  
  const GroupAttendanceUI({
    super.key,
    required this.displayTitle,
    required this.week,
    required this.students,
    required this.attendanceData,
    required this.isLoading,
    required this.isSaving,
    required this.onAttendanceToggled,
    required this.onToggleAllForActivity,
    required this.onSave,
    required this.onBack,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('تسجيل حضور المجموعة', 
              style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
            Text(
              '$displayTitle - الأسبوع: $week',
              style: GoogleFonts.tajawal(fontSize: 12),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (!isLoading && students.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: isSaving ? null : onSave,
              tooltip: 'حفظ الحضور',
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : students.isEmpty
              ? _buildEmptyState()
              : _buildAttendanceTable(),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group_off, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'لا يوجد طلاب في هذا المستوى',
            style: GoogleFonts.tajawal(fontSize: 16),
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onBack,
            child: Text('رجوع', style: GoogleFonts.tajawal()),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAttendanceTable() {
    return Column(
      children: [
        // HEADER WITH QUICK ACTIONS
        Card(
          margin: const EdgeInsets.all(8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildActivityHeader('القداس', Icons.church, Colors.blue),
                    _buildActivityHeader('الشموسية', Icons.lightbulb_outline, Colors.orange),
                    _buildActivityHeader('مدارس الأحد', Icons.school, Colors.green),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'عدد الطلاب: ${students.length}',
                      style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${_getCheckedCount('القداس')}/${students.length} حضر القداس',
                          style: GoogleFonts.tajawal(fontSize: 12, color: Colors.blue),
                        ),
                        Text(
                          '${_getCheckedCount('الشموسية')}/${students.length} حضر الشموسية',
                          style: GoogleFonts.tajawal(fontSize: 12, color: Colors.orange),
                        ),
                      ],
                    ),
                  ],
                ),
                // SMART RULE NOTE
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[100]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'ملاحظة: عند تحديد "الشموسية" سيتم تحديد "القداس" تلقائياً',
                          style: GoogleFonts.tajawal(
                            fontSize: 11,
                            color: Colors.blue[800],
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // ATTENDANCE TABLE
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columnSpacing: 20,
                headingRowHeight: 60,
                dataRowHeight: 50,
                columns: [
                  DataColumn(
                    label: Container(
                      width: 150,
                      child: const Text(
                        'اسم الطالب',
                        style: TextStyle(fontWeight: FontWeight.bold),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  DataColumn(
                    label: _buildHeaderCell('القداس', Icons.church, Colors.blue),
                  ),
                  DataColumn(
                    label: _buildHeaderCell('الشموسية', Icons.lightbulb_outline, Colors.orange),
                  ),
                  DataColumn(
                    label: _buildHeaderCell('مدارس الأحد', Icons.school, Colors.green),
                  ),
                ],
                rows: students.map((student) {
                  final studentAttendance = attendanceData[student.id] ?? {
                    'القداس': false,
                    'الشموسية': false,
                    'مدارس الأحد': false,
                  };

                  return DataRow(
                    cells: [
                      // STUDENT NAME
                      DataCell(
                        Container(
                          width: 150,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                style: GoogleFonts.tajawal(fontSize: 14),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                student.classYear,
                                style: GoogleFonts.tajawal(fontSize: 10, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ),
                      // القداس Checkbox
                      DataCell(
                        Center(
                          child: Transform.scale(
                            scale: 1.3,
                            child: Checkbox(
                              value: studentAttendance['القداس'] ?? false,
                              onChanged: (value) => onAttendanceToggled(student.id, 'القداس', value ?? false),
                              activeColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // الشموسية Checkbox
                      DataCell(
                        Center(
                          child: Transform.scale(
                            scale: 1.3,
                            child: Checkbox(
                              value: studentAttendance['الشموسية'] ?? false,
                              onChanged: (value) => onAttendanceToggled(student.id, 'الشموسية', value ?? false),
                              activeColor: Colors.orange,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                      // مدارس الأحد Checkbox
                      DataCell(
                        Center(
                          child: Transform.scale(
                            scale: 1.3,
                            child: Checkbox(
                              value: studentAttendance['مدارس الأحد'] ?? false,
                              onChanged: (value) => onAttendanceToggled(student.id, 'مدارس الأحد', value ?? false),
                              activeColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ),

        // SAVE BUTTON
        Padding(
          padding: const EdgeInsets.all(16),
          child: isSaving
              ? const CircularProgressIndicator()
              : ElevatedButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.save),
                  label: Text(
                    'حفظ حضور المجموعة',
                    style: GoogleFonts.tajawal(fontSize: 16),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    backgroundColor: Colors.blue,
                  ),
                ),
        ),
      ],
    );
  }
  
  Widget _buildActivityHeader(String activity, IconData icon, Color color) {
    final allSelected = students.isNotEmpty && 
        students.every((student) => attendanceData[student.id]?[activity] == true);
    final noneSelected = students.isEmpty || 
        students.every((student) => attendanceData[student.id]?[activity] != true);

    return Column(
      children: [
        IconButton(
          icon: Icon(icon, color: color, size: 28),
          onPressed: () {
            onToggleAllForActivity(activity, !allSelected);
          },
          tooltip: allSelected ? 'إلغاء تحديد الكل' : 'تحديد الكل',
        ),
        Text(
          activity,
          style: GoogleFonts.tajawal(fontSize: 11),
        ),
        Text(
          allSelected ? 'الكل' : noneSelected ? 'لا أحد' : 'بعض',
          style: GoogleFonts.tajawal(fontSize: 10, color: color),
        ),
      ],
    );
  }
  
  Widget _buildHeaderCell(String activity, IconData icon, Color color) {
    final allSelected = students.isNotEmpty && 
        students.every((student) => attendanceData[student.id]?[activity] == true);

    return InkWell(
      onTap: () => onToggleAllForActivity(activity, !allSelected),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 4),
            Text(
              activity,
              style: GoogleFonts.tajawal(fontSize: 12, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Text(
              allSelected ? '✓ الكل' : '',
              style: GoogleFonts.tajawal(fontSize: 10, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
  
  int _getCheckedCount(String activity) {
    return students.where((student) {
      return attendanceData[student.id]?[activity] == true;
    }).length;
  }
}