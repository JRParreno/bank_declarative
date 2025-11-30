/// Form entity - Domain layer
/// Pure business object with no external dependencies
class FormEntity {
  final String formId;
  final String formTitle;
  final String? formDescription;
  final List<FieldEntity> fields;

  const FormEntity({
    required this.formId,
    required this.formTitle,
    this.formDescription,
    required this.fields,
  });
}

/// Field entity - Domain layer
class FieldEntity {
  final String fieldId;
  final String fieldType;
  final String label;
  final String? placeholder;
  final bool isRequired;
  final List<ValidationRuleEntity> validationRules;
  final Map<String, dynamic>? uiConfig;
  final List<FieldDependencyEntity>? dependencies;

  const FieldEntity({
    required this.fieldId,
    required this.fieldType,
    required this.label,
    this.placeholder,
    required this.isRequired,
    required this.validationRules,
    this.uiConfig,
    this.dependencies,
  });
}

/// Validation rule entity - Domain layer
class ValidationRuleEntity {
  final String ruleType;
  final dynamic value;
  final String? errorMessage;
  final String? pattern;

  const ValidationRuleEntity({
    required this.ruleType,
    this.value,
    this.errorMessage,
    this.pattern,
  });
}

/// Field dependency entity - Domain layer
class FieldDependencyEntity {
  final String fieldId;
  final bool required;
  final String? action;

  const FieldDependencyEntity({
    required this.fieldId,
    required this.required,
    this.action,
  });
}

