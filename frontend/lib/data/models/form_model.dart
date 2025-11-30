import '../../domain/entities/form_entity.dart';

/// Form model - Data layer
/// Extends FormEntity and handles JSON serialization
class FormModel extends FormEntity {
  const FormModel({
    required super.formId,
    required super.formTitle,
    super.formDescription,
    required super.fields,
  });

  factory FormModel.fromJson(Map<String, dynamic> json) {
    return FormModel(
      formId: json['form_id']?.toString() ?? '',
      formTitle: json['form_title']?.toString() ?? '',
      formDescription: json['form_description']?.toString(),
      fields:
          (json['fields'] as List<dynamic>?)
              ?.map((field) {
                if (field is Map<String, dynamic>) {
                  return FieldModel.fromJson(field);
                }
                return null;
              })
              .whereType<FieldModel>()
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'form_id': formId,
      'form_title': formTitle,
      'form_description': formDescription,
      'fields': fields.map((field) => (field as FieldModel).toJson()).toList(),
    };
  }
}

/// Field model - Data layer
class FieldModel extends FieldEntity {
  const FieldModel({
    required super.fieldId,
    required super.fieldType,
    required super.label,
    super.placeholder,
    required super.isRequired,
    required super.validationRules,
    super.uiConfig,
    super.dependencies,
  });

  factory FieldModel.fromJson(Map<String, dynamic> json) {
    return FieldModel(
      fieldId: json['field_id']?.toString() ?? '',
      fieldType: json['field_type']?.toString() ?? 'text',
      label: json['label']?.toString() ?? '',
      placeholder: json['placeholder']?.toString(),
      isRequired: json['is_required'] as bool? ?? false,
      validationRules:
          (json['validation_rules'] as List<dynamic>?)
              ?.map((rule) {
                if (rule is Map<String, dynamic>) {
                  return ValidationRuleModel.fromJson(rule);
                }
                return null;
              })
              .whereType<ValidationRuleModel>()
              .toList() ??
          [],
      uiConfig: json['ui_config'] as Map<String, dynamic>?,
      dependencies: (json['dependencies'] as List<dynamic>?)
          ?.map((dep) {
            if (dep is Map<String, dynamic>) {
              return FieldDependencyModel.fromJson(dep);
            }
            return null;
          })
          .whereType<FieldDependencyModel>()
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'field_id': fieldId,
      'field_type': fieldType,
      'label': label,
      'placeholder': placeholder,
      'is_required': isRequired,
      'validation_rules': validationRules
          .map((rule) => (rule as ValidationRuleModel).toJson())
          .toList(),
      'ui_config': uiConfig,
      'dependencies': dependencies
          ?.map((dep) => (dep as FieldDependencyModel).toJson())
          .toList(),
    };
  }
}

/// Validation rule model - Data layer
class ValidationRuleModel extends ValidationRuleEntity {
  const ValidationRuleModel({
    required super.ruleType,
    super.value,
    super.errorMessage,
    super.pattern,
  });

  factory ValidationRuleModel.fromJson(Map<String, dynamic> json) {
    return ValidationRuleModel(
      ruleType: json['rule_type']?.toString() ?? '',
      value: json['value'],
      errorMessage: json['error_message']?.toString(),
      pattern: json['pattern']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rule_type': ruleType,
      'value': value,
      'error_message': errorMessage,
      'pattern': pattern,
    };
  }
}

/// Field dependency model - Data layer
class FieldDependencyModel extends FieldDependencyEntity {
  const FieldDependencyModel({
    required super.fieldId,
    required super.required,
    super.action,
  });

  factory FieldDependencyModel.fromJson(Map<String, dynamic> json) {
    return FieldDependencyModel(
      fieldId: json['field_id']?.toString() ?? '',
      required: json['required'] as bool? ?? false,
      action: json['action']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'field_id': fieldId, 'required': required, 'action': action};
  }
}

