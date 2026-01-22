import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/person.dart';  // ADD THIS IMPORT

class AllNamesUI extends StatelessWidget {
  final List<Person> filteredPersons;
  final bool isLoading;
  final bool hasError;
  final String errorMessage;
  final bool isAdmin;
  final String currentService;
  final bool canAddPerson;
  
  final Function() onRefresh;
  final Function() onAddPerson;
  final Function(Person) onPersonTap;
  final Function() onRetry;
  
  const AllNamesUI({
    super.key,
    required this.filteredPersons,
    required this.isLoading,
    required this.hasError,
    required this.errorMessage,
    required this.isAdmin,
    required this.currentService,
    required this.canAddPerson,
    required this.onRefresh,
    required this.onAddPerson,
    required this.onPersonTap,
    required this.onRetry,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isAdmin ? 'قائمة جميع الطلاب' : 'طلاب خدمة $currentService',
          style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold)
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: onRefresh,
            tooltip: 'تحديث البيانات',
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: canAddPerson
          ? FloatingActionButton(
              heroTag: 'add_person_all_names',
              onPressed: onAddPerson,
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
  
  Widget _buildBody() {
    if (hasError) {
      return _buildErrorState();
    }
    
    if (isLoading && filteredPersons.isEmpty) {
      return _buildLoadingState();
    }
    
    if (filteredPersons.isEmpty) {
      return _buildEmptyState();
    }
    
    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.builder(
        itemCount: filteredPersons.length,
        itemBuilder: (context, index) {
          final person = filteredPersons[index];
          final percentages = person.getAttendancePercentage();
          
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            elevation: 2,
            child: InkWell(
              onTap: () => onPersonTap(person),
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(person.name.isNotEmpty ? person.name[0] : '?'),
                  backgroundColor: _getColorByAttendance(person.overallAttendance),
                ),
                title: Text(
                  person.name,
                  style: GoogleFonts.tajawal(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('العمر: ${person.age} سنة - ${person.classYear}',
                      style: GoogleFonts.tajawal()),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _buildAttendanceChip('القداس', percentages['القداس']!),
                        const SizedBox(width: 4),
                        _buildAttendanceChip('الشموسية', percentages['الشموسية']!),
                        const SizedBox(width: 4),
                        _buildAttendanceChip('مدارس الأحد', percentages['مدارس الأحد']!),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 20),
          Text('جاري تحميل البيانات...'),
        ],
      ),
    );
  }
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.group, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            isAdmin ? 'لا يوجد طلاب مسجلين' : 'لا يوجد طلاب في خدمتك',
            style: GoogleFonts.tajawal(fontSize: 20),
          ),
          const SizedBox(height: 10),
          Text(
            isAdmin ? 'أضف طلاباً جديدين' : 'اتصل بالمسؤول لإضافة طلاب',
            style: GoogleFonts.tajawal(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 20),
          if (isAdmin)
            ElevatedButton.icon(
              onPressed: onAddPerson,
              icon: const Icon(Icons.person_add),
              label: Text('إضافة طالب', style: GoogleFonts.tajawal()),
            ),
        ],
      ),
    );
  }
  
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            Text(
              'خطأ في الاتصال',
              style: GoogleFonts.tajawal(fontSize: 20, color: Colors.red),
            ),
            const SizedBox(height: 10),
            Text(
              errorMessage,
              style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text('إعادة المحاولة', style: GoogleFonts.tajawal()),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildAttendanceChip(String label, double percentage) {
    Color color = percentage > 75 ? Colors.green :
                  percentage > 50 ? Colors.orange : Colors.red;
    
    return Chip(
      label: Text('${percentage.toStringAsFixed(0)}%',
        style: GoogleFonts.tajawal(fontSize: 10)),
      backgroundColor: color.withOpacity(0.1),
      labelStyle: TextStyle(color: color, fontSize: 10),
      visualDensity: VisualDensity.compact,
    );
  }
  
  Color _getColorByAttendance(double percentage) {
    if (percentage > 75) return Colors.green;
    if (percentage > 50) return Colors.orange;
    return Colors.red;
  }
}