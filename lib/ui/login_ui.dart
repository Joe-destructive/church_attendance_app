import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LoginUI extends StatelessWidget {
  final String currentCopticYear;
  final bool is1ToutToday;
  final bool emergencyMode;
  final String selectedService;
  final String keyInput;
  final bool isLoading;
  final bool showPassword;
  final String errorMessage;
  final List<String> services;
  
  final Function() onIconTap;
  final Function(String) onServiceChanged;
  final Function(String) onKeyChanged;
  final Function() onTogglePassword;
  final Function() onLogin;
  
  const LoginUI({
    super.key,
    required this.currentCopticYear,
    required this.is1ToutToday,
    required this.emergencyMode,
    required this.selectedService,
    required this.keyInput,
    required this.isLoading,
    required this.showPassword,
    required this.errorMessage,
    required this.services,
    required this.onIconTap,
    required this.onServiceChanged,
    required this.onKeyChanged,
    required this.onTogglePassword,
    required this.onLogin,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue, Colors.lightBlueAccent],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Church icon with emergency tap
                GestureDetector(
                  onTap: onIconTap,
                  child: Stack(
                    children: [
                      Icon(
                        Icons.church, 
                        size: 80, 
                        color: Colors.white,
                      ),
                      if (emergencyMode)
                        Positioned(
                          right: 0,
                          top: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.emergency,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 20),
                Text('نظام حضور الكنيسة',
                  style: GoogleFonts.tajawal(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text('السنة القبطية: $currentCopticYear',
                  style: GoogleFonts.tajawal(fontSize: 16, color: Colors.white70),
                ),
                
                if (emergencyMode)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.red),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.emergency, size: 14, color: Colors.red),
                        const SizedBox(width: 4),
                        Text('تم توليد مفاتيح الطوارئ', 
                          style: GoogleFonts.tajawal(
                            fontSize: 12,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          )),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 40),
                
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Text('تسجيل الدخول',
                          style: GoogleFonts.tajawal(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                        const SizedBox(height: 24),
                        
                        DropdownButtonFormField<String>(
                          value: selectedService.isNotEmpty ? selectedService : null,
                          decoration: InputDecoration(
                            labelText: 'اختر الخدمة',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.group),
                            labelStyle: GoogleFonts.tajawal(),
                          ),
                          items: services.map((service) {
                            final isAdmin = service == 'admin';
                            return DropdownMenuItem(
                              value: service,
                              child: Text(
                                isAdmin ? 'مسؤول النظام' : service,
                                style: GoogleFonts.tajawal(
                                  color: isAdmin ? Colors.red : Colors.black,
                                  fontWeight: isAdmin ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (value != null) onServiceChanged(value);
                          },
                        ),
                        
                        const SizedBox(height: 20),
                        
                        TextFormField(
                          onChanged: onKeyChanged,
                          decoration: InputDecoration(
                            labelText: 'أدخل المفتاح',
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(Icons.key),
                            suffixIcon: IconButton(
                              icon: Icon(showPassword ? Icons.visibility_off : Icons.visibility),
                              onPressed: onTogglePassword,
                            ),
                            labelStyle: GoogleFonts.tajawal(),
                          ),
                          obscureText: !showPassword,
                        ),
                        
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text('تنسيق المفتاح: [الخدمة]-[السنة]-[6 أحرف]',
                            style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        if (errorMessage.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.red[50],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.red[100]!),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: Colors.red, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(errorMessage,
                                    style: GoogleFonts.tajawal(
                                      fontSize: 14,
                                      color: Colors.red[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        if (errorMessage.isNotEmpty) const SizedBox(height: 20),
                        
                        isLoading
                            ? const CircularProgressIndicator()
                            : ElevatedButton(
                                onPressed: onLogin,
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  backgroundColor: Colors.blue,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text('دخول',
                                  style: GoogleFonts.tajawal(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                        
                        const SizedBox(height: 16),
                        
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.blue[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.info_outline, color: Colors.blue[700], size: 18),
                                  const SizedBox(width: 8),
                                  Text('معلومات',
                                    style: GoogleFonts.tajawal(
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '• المفاتيح تتجدد تلقائياً في 1 توت كل عام\n'
                                '• المفتاح خاص بكل خدمة ولا يمكن مشاركته\n'
                                '• تواصل مع المسؤول لأي مساعدة',
                                style: GoogleFonts.tajawal(
                                  fontSize: 12,
                                  color: Colors.grey[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 30),
                Text('© 2024 نظام حضور الكنيسة',
                  style: GoogleFonts.tajawal(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}