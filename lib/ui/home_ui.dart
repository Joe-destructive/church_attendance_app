import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class HomeUI extends StatelessWidget {
  final String currentService;
  final bool isAdmin;
  final bool canAccessGroupAttendance;
  final String? serviceClassGradeFilter;
  
  final Function() onLogout;
  final Function() onAllNames;
  final Function() onGroupAttendance;
  final Function() onGroupData;
  final Function() onAddPerson;
  
  const HomeUI({
    super.key,
    required this.currentService,
    required this.isAdmin,
    required this.canAccessGroupAttendance,
    required this.serviceClassGradeFilter,
    required this.onLogout,
    required this.onAllNames,
    required this.onGroupAttendance,
    required this.onGroupData,
    required this.onAddPerson,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text('نظام حضور الكنيسة', 
              style: GoogleFonts.tajawal(fontSize: 22, fontWeight: FontWeight.bold)
            ),
            if (currentService.isNotEmpty)
              Text(
                isAdmin ? 'مسؤول النظام' : 'خدمة: $currentService',
                style: GoogleFonts.tajawal(fontSize: 12),
              ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: onLogout,
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App Icon
            Icon(
              Icons.church,
              size: 80,
              color: Colors.blue[700],
            ),
            const SizedBox(height: 20),
            Text(
              isAdmin 
                ? 'مرحباً بك مسؤول النظام'
                : 'مرحباً بك في خدمة $currentService',
              style: GoogleFonts.tajawal(
                fontSize: 18,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 40),
            
            // Menu Buttons Grid
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: 1.2,
                    children: [
                      // Button 1: All Names
                      _buildMenuButton(
                        icon: Icons.list_alt,
                        label: 'قائمة الطلاب',
                        color: Colors.blue,
                        onPressed: onAllNames,
                      ),
                      
                      // Button 2: Group Attendance (if accessible)
                      if (canAccessGroupAttendance)
                        _buildMenuButton(
                          icon: Icons.assignment_turned_in,
                          label: 'تسجيل حضور المجموعة',
                          color: Colors.green,
                          onPressed: onGroupAttendance,
                        ),
                      
                      // Button 3: Group Data
                      _buildMenuButton(
                        icon: Icons.table_chart,
                        label: 'بيانات الطلاب',
                        color: Colors.orange,
                        onPressed: onGroupData,
                      ),
                      
                      // Button 4: Add Person
                      _buildMenuButton(
                        icon: Icons.person_add,
                        label: 'إضافة طالب جديد',
                        color: Colors.purple,
                        onPressed: onAddPerson,
                      ),
                    ],
                  );
                },
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Service Info
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isAdmin ? Icons.admin_panel_settings : Icons.group,
                    color: isAdmin ? Colors.red : Colors.blue[600],
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isAdmin 
                        ? 'صلاحية كاملة على جميع البيانات'
                        : 'الصلاحية مقصورة على خدمة $currentService فقط',
                      style: GoogleFonts.tajawal(
                        fontSize: 12,
                        color: Colors.grey[600],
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
    );
  }
  
  Widget _buildMenuButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 32, color: color),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  label,
                  style: GoogleFonts.tajawal(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}