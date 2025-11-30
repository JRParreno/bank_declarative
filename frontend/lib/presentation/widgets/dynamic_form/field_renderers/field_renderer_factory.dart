import 'package:flutter/material.dart';
import '../../../../data/dto/form_dto.dart';
import 'text_field_renderer.dart';
import 'dropdown_field_renderer.dart';
import 'date_field_renderer.dart';
import 'radio_field_renderer.dart';
import 'checkbox_field_renderer.dart';
import 'textarea_field_renderer.dart';

/// Field Renderer Factory - Creates appropriate field renderer based on field type
class FieldRendererFactory {
  static Widget buildField({
    required FieldDto field,
    required dynamic value,
    String? error,
    required Map<String, dynamic> formValues,
    required Function(dynamic) onChanged,
    Key? key,
  }) {
    switch (field.fieldType) {
      case 'text':
      case 'email':
      case 'phone':
      case 'number':
        return TextFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          onChanged: onChanged,
        );

      case 'dropdown':
        return DropdownFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          formValues: formValues,
          onChanged: onChanged,
        );

      case 'date':
        return DateFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          onChanged: onChanged,
        );

      case 'radio':
        return RadioFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          formValues: formValues,
          onChanged: onChanged,
        );

      case 'checkbox':
        return CheckboxFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          onChanged: onChanged,
        );

      case 'textarea':
        return TextareaFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          onChanged: onChanged,
        );

      default:
        return TextFieldRenderer(
          key: key,
          field: field,
          value: value,
          error: error,
          onChanged: onChanged,
        );
    }
  }
}

