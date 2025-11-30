import '../../domain/entities/form_entity.dart';

/// Form DTO - Presentation layer
class FormDto {
  final String formId;
  final String formTitle;
  final String? formDescription;
  final List<FieldDto> fields;

  const FormDto({
    required this.formId,
    required this.formTitle,
    this.formDescription,
    required this.fields,
  });

  factory FormDto.fromEntity(FormEntity entity) {
    return FormDto(
      formId: entity.formId,
      formTitle: entity.formTitle,
      formDescription: entity.formDescription,
      fields: entity.fields.map((field) => FieldDto.fromEntity(field)).toList(),
    );
  }
}

/// Field DTO - Presentation layer
class FieldDto {
  final String fieldId;
  final String fieldType;
  final String label;
  final String? placeholder;
  final bool isRequired;
  final List<ValidationRuleDto> validationRules;
  final Map<String, dynamic>? uiConfig;
  final List<FieldDependencyDto>? dependencies;

  const FieldDto({
    required this.fieldId,
    required this.fieldType,
    required this.label,
    this.placeholder,
    required this.isRequired,
    required this.validationRules,
    this.uiConfig,
    this.dependencies,
  });

  factory FieldDto.fromEntity(FieldEntity entity) {
    return FieldDto(
      fieldId: entity.fieldId,
      fieldType: entity.fieldType,
      label: entity.label,
      placeholder: entity.placeholder,
      isRequired: entity.isRequired,
      validationRules: entity.validationRules
          .map((rule) => ValidationRuleDto.fromEntity(rule))
          .toList(),
      uiConfig: entity.uiConfig,
      dependencies: entity.dependencies
          ?.map((dep) => FieldDependencyDto.fromEntity(dep))
          .toList(),
    );
  }
}

/// Validation rule DTO - Presentation layer
class ValidationRuleDto {
  final String ruleType;
  final dynamic value;
  final String? errorMessage;
  final String? pattern;

  const ValidationRuleDto({
    required this.ruleType,
    this.value,
    this.errorMessage,
    this.pattern,
  });

  factory ValidationRuleDto.fromEntity(ValidationRuleEntity entity) {
    return ValidationRuleDto(
      ruleType: entity.ruleType,
      value: entity.value,
      errorMessage: entity.errorMessage,
      pattern: entity.pattern,
    );
  }
}

/// Field dependency DTO - Presentation layer
class FieldDependencyDto {
  final String fieldId;
  final bool required;
  final String? action;

  const FieldDependencyDto({
    required this.fieldId,
    required this.required,
    this.action,
  });

  factory FieldDependencyDto.fromEntity(FieldDependencyEntity entity) {
    return FieldDependencyDto(
      fieldId: entity.fieldId,
      required: entity.required,
      action: entity.action,
    );
  }
}
