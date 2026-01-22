import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/person.dart';

class ProfileUI extends StatelessWidget {
  final Person person;
  final Map<String, double> percentages;
  final double overallAttendance;
  
  final Function() onEdit;
  final Function() onAttendance;
  final Function() onDelete;
  
  const ProfileUI({
    super.key,
    required this.person,
    required this.percentages,
    required this.overallAttendance,
    required this.onEdit,
    required this.onAttendance,
    required this.onDelete,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ملف الشخص', 
          style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: onEdit,
            tooltip: 'تعديل',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: _getColorByAttendance(overallAttendance),
                    child: Text(
                      person.name.isNotEmpty ? person.name[0] : '?',
                      style: const TextStyle(fontSize: 40, color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    person.name,
                    style: GoogleFonts.tajawal(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'العمر: ${person.age} سنة',
                    style: GoogleFonts.tajawal(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ملخص الحضور',
                      style: GoogleFonts.tajawal(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildAttendanceProgress('القداس', percentages['القداس']!),
                    const SizedBox(height: 12),
                    _buildAttendanceProgress('الشموسية', percentages['الشموسية']!),
                    const SizedBox(height: 12),
                    _buildAttendanceProgress('مدارس الأحد', percentages['مدارس الأحد']!),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'المعدل العام',
                          style: GoogleFonts.tajawal(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${overallAttendance.toStringAsFixed(1)}%',
                          style: GoogleFonts.tajawal(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: _getColorByAttendance(overallAttendance),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'المعلومات الشخصية',
                      style: GoogleFonts.tajawal(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildInfoRow(Icons.phone, 'رقم الموبايل', person.phone),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.cake, 
                      'تاريخ الميلاد', 
                      DateFormat('yyyy-MM-dd').format(person.birthDate)
                    ),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.person_outline, 
                      'أب الاعتراف', 
                      person.fatherConfession
                    ),
                    if (person.fatherConfessionPhone.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 8, left: 32),
                        child: Text(
                          'هاتف أب الاعتراف: ${person.fatherConfessionPhone}',
                          style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey[600]),
                        ),
                      ),
                    const SizedBox(height: 12),
                    _buildInfoRow(Icons.school, 'الصف', _formatClassGrade(person.classGrade)),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      Icons.calendar_today, 
                      'تاريخ التسجيل', 
                      DateFormat('yyyy-MM-dd').format(person.createdAt)
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onAttendance,
                    icon: const Icon(Icons.assignment_turned_in),
                    label: Text('تسجيل الحضور', style: GoogleFonts.tajawal()),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.blue,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete, color: Colors.white),
                    label: Text('حذف', style: GoogleFonts.tajawal(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            if (person.attendance.isNotEmpty) ...[
              Text(
                'سجل الحضور',
                style: GoogleFonts.tajawal(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ...person.attendance.entries.map((entry) {
                final week = entry.key;
                final activities = entry.value;
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(
                      'أسبوع: $week',
                      style: GoogleFonts.tajawal(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        if (activities['القداس'] == true)
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              const SizedBox(width: 8),
                              Text('القداس', style: GoogleFonts.tajawal()),
                            ],
                          ),
                        if (activities['الشموسية'] == true)
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              const SizedBox(width: 8),
                              Text('الشموسية', style: GoogleFonts.tajawal()),
                            ],
                          ),
                        if (activities['مدارس الأحد'] == true)
                          Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              const SizedBox(width: 8),
                              Text('مدارس الأحد', style: GoogleFonts.tajawal()),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildAttendanceProgress(String label, double percentage) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: GoogleFonts.tajawal(fontSize: 16)),
            Text('${percentage.toStringAsFixed(1)}%', 
              style: GoogleFonts.tajawal(
                fontSize: 16,
                color: _getColorByAttendance(percentage),
                fontWeight: FontWeight.bold,
              )),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: percentage / 100,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(_getColorByAttendance(percentage)),
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
  
  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.blue, size: 20),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.tajawal(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: GoogleFonts.tajawal(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  String _formatClassGrade(String classGrade) {
    // This would import class_hierarchy if needed
    // For simplicity, just return the classGrade
    return classGrade;
  }
  
  Color _getColorByAttendance(double percentage) {
    if (percentage > 75) return Colors.green;
    if (percentage > 50) return Colors.orange;
    return Colors.red;
  }
}