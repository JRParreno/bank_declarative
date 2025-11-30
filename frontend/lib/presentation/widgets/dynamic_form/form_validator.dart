import '../../../data/dto/form_dto.dart';

/// Form Validator - Validates form fields based on validation rules
class FormValidator {
  String? validateField(
    FieldDto field,
    dynamic value,
    Map<String, dynamic> formValues,
  ) {
    // Check required
    if (field.isRequired) {
      bool isEmpty = false;
      
      // Handle different types of empty values
      if (value == null) {
        isEmpty = true;
      } else if (value is bool) {
        isEmpty = value == false; // For checkboxes, false means not accepted
      } else if (value is String) {
        isEmpty = value.isEmpty || value == '';
      } else if (value is List) {
        isEmpty = value.isEmpty;
      } else if (value is num) {
        isEmpty = false; // Numbers are not empty
      }
      
      if (isEmpty) {
        final requiredRule = field.validationRules.firstWhere(
          (rule) => rule.ruleType == 'required',
          orElse: () => ValidationRuleDto(
            ruleType: 'required',
            errorMessage: '${field.label} is required',
          ),
        );
        return requiredRule.errorMessage ?? '${field.label} is required';
      }
    }

    // If field is not required and empty, skip other validations
    // For boolean fields (checkboxes), false is a valid value if not required
    if (value == null || value == '' || (value is bool && value == false && !field.isRequired)) {
      return null;
    }

    // Apply other validation rules
    for (final rule in field.validationRules) {
      if (rule.ruleType == 'required') continue; // Already checked

      final error = _validateRule(rule, value, field.fieldType);
      if (error != null) {
        return error;
      }
    }

    return null;
  }

  String? _validateRule(
    ValidationRuleDto rule,
    dynamic value,
    String fieldType,
  ) {
    switch (rule.ruleType) {
      case 'min_length':
        if (value is String && value.length < (rule.value as int)) {
          return rule.errorMessage ??
              'Must be at least ${rule.value} characters';
        }
        break;

      case 'max_length':
        if (value is String && value.length > (rule.value as int)) {
          return rule.errorMessage ?? 'Cannot exceed ${rule.value} characters';
        }
        break;

      case 'min_value':
        final numValue = _toNumber(value);
        if (numValue != null && numValue < (rule.value as num)) {
          return rule.errorMessage ?? 'Must be at least ${rule.value}';
        }
        break;

      case 'max_value':
        final numValue = _toNumber(value);
        if (numValue != null && numValue > (rule.value as num)) {
          return rule.errorMessage ?? 'Cannot exceed ${rule.value}';
        }
        break;

      case 'email':
        if (value is String && !_isValidEmail(value)) {
          return rule.errorMessage ?? 'Please enter a valid email address';
        }
        break;

      case 'regex':
        if (value is String && rule.pattern != null) {
          final regex = RegExp(rule.pattern!);
          if (!regex.hasMatch(value)) {
            return rule.errorMessage ?? 'Invalid format';
          }
        }
        break;

      case 'age':
        if (value is DateTime && rule.value != null) {
          final minAge = rule.value as int;
          final age = DateTime.now().year - value.year;
          if (age < minAge) {
            return rule.errorMessage ??
                'You must be at least $minAge years old';
          }
        }
        break;
    }

    return null;
  }

  num? _toNumber(dynamic value) {
    if (value is num) return value;
    if (value is String) return num.tryParse(value);
    return null;
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
}

