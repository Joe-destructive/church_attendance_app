class ClassHierarchy {
  static final Map<String, Map<String, List<String>>> hierarchy = {
    'إبتدائي': {
      'مرحلة أ': ['أولى', 'تانية'],
      'مرحلة ب': ['تالتة', 'رابعة'],
      'مرحلة ج': ['خامسة', 'سادسة'],
    },
    'إعدادي': {
      '': ['أولى إعدادي', 'تانية إعدادي', 'تالتة إعدادي'],
    },
    'ثانوي': {
      '': ['أولى ثانوي', 'تانية ثانوي', 'تالتة ثانوي'],
    },
  };

  static List<String> get levels => hierarchy.keys.toList();
  
  static List<String> getStages(String level) {
    return hierarchy[level]?.keys.where((stage) => stage.isNotEmpty).toList() ?? [];
  }
  
  static List<String> getYears(String level, String stage) {
    return hierarchy[level]?[stage] ?? [];
  }
  
  static String buildClassString(String level, String stage, String year) {
    if (stage.isEmpty) {
      return '$level|$year';
    }
    return '$level|$stage|$year';
  }
  
  static List<String> parseClassString(String classString) {
    return classString.split('|');
  }
}