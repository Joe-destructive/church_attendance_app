class FatherConfession {
  static final List<String> predefinedFathers = [
    'أبونا تداوس',
    'أبونا تواضروس',
    'أبونا توما',
    'أبونا ثاؤفيلوس',
    'Another',
  ];

  static bool isAnother(String fatherName) {
    return fatherName == 'Another';
  }
}