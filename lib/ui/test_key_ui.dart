import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TestKeyUI extends StatelessWidget {
  final String currentCopticYear;
  final bool is1Tout;
  final bool isGenerating;
  final String message;
  final bool emailAppOpened;
  final Map<String, String>? generatedKeys;
  final String? adminKey;
  
  final Function() onGenerateKeys;
  final Function() onShowKeys;
  final Function() onShowAllKeys;
  
  const TestKeyUI({
    super.key,
    required this.currentCopticYear,
    required this.is1Tout,
    required this.isGenerating,
    required this.message,
    required this.emailAppOpened,
    required this.generatedKeys,
    required this.adminKey,
    required this.onGenerateKeys,
    required this.onShowKeys,
    required this.onShowAllKeys,
  });
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('اختبار توليد المفاتيح', 
          style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Info Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.blue),
                        const SizedBox(width: 10),
                        Text('معلومات',
                          style: GoogleFonts.tajawal(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text('• السنة القبطية الحالية: $currentCopticYear',
                      style: GoogleFonts.tajawal(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('• 1 توت اليوم: ${is1Tout ? "نعم" : "لا"}',
                      style: GoogleFonts.tajawal(fontSize: 16)),
                    const SizedBox(height: 8),
                    Text('• الوقت: ${DateTime.now().toLocal()}',
                      style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey)),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Generate Button
            ElevatedButton.icon(
              onPressed: isGenerating ? null : onGenerateKeys,
              icon: isGenerating 
                  ? CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                  : const Icon(Icons.key),
              label: Text(
                isGenerating ? 'جاري التوليد...' : 'توليد المفاتيح الآن',
                style: GoogleFonts.tajawal(fontSize: 18),
              ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
                backgroundColor: Colors.green,
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Show Keys Button (after generation)
            if (generatedKeys != null)
              ElevatedButton.icon(
                onPressed: onShowKeys,
                icon: const Icon(Icons.visibility),
                label: Text(
                  'عرض المفاتيح المولدة',
                  style: GoogleFonts.tajawal(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.blue,
                ),
              ),
            
            const SizedBox(height: 24),
            
            // Message Display
            if (message.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: message.contains('✅') ? Colors.green[50] : Colors.red[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: message.contains('✅') ? Colors.green[100]! : Colors.red[100]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          message.contains('✅') ? Icons.check_circle : Icons.error,
                          color: message.contains('✅') ? Colors.green : Colors.red,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            message,
                            style: GoogleFonts.tajawal(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            
            const Spacer(),
            
            // Instructions
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('الحقيقة حول إرسال البريد:',
                      style: GoogleFonts.tajawal(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('• التطبيق يمكنه فقط فتح تطبيق البريد\n'
                        '• لا يمكنه إرسال البريد تلقائياً\n'
                        '• يجب عليك إكمال الإرسال يدوياً\n'
                        '• المفاتيح تحفظ دائماً محلياً ويمكن نسخها',
                      style: GoogleFonts.tajawal(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}