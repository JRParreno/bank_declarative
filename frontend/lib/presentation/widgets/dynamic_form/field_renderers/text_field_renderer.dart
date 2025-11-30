import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../data/dto/form_dto.dart';

/// Text Field Renderer - Renders text, email, phone, and number fields
class TextFieldRenderer extends StatelessWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;

  const TextFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.onChanged,
  });

  TextInputType _getInputType() {
    switch (field.fieldType) {
      case 'email':
        return TextInputType.emailAddress;
      case 'phone':
        return TextInputType.phone;
      case 'number':
        return TextInputType.number;
      default:
        return TextInputType.text;
    }
  }

  TextInputFormatter? _getInputFormatter() {
    if (field.fieldType == 'phone') {
      return FilteringTextInputFormatter.digitsOnly;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: key,
      initialValue: value?.toString(),
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.placeholder,
        errorText: error,
        border: const OutlineInputBorder(),
      ),
      keyboardType: _getInputType(),
      inputFormatters: _getInputFormatter() != null
          ? [_getInputFormatter()!]
          : null,
      textCapitalization: field.uiConfig?['capitalization'] == 'words'
          ? TextCapitalization.words
          : TextCapitalization.none,
      onChanged: (value) => onChanged(value),
      validator: error != null ? (_) => error : null,
    );
  }
}

