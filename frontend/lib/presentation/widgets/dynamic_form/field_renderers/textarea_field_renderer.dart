import 'package:flutter/material.dart';
import '../../../../data/dto/form_dto.dart';

/// Textarea Field Renderer - Renders multi-line text fields
class TextareaFieldRenderer extends StatelessWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;

  const TextareaFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final minLines = field.uiConfig?['min_lines'] as int? ?? 2;
    final maxLines = field.uiConfig?['max_lines'] as int? ?? 5;

    return TextFormField(
      key: key,
      initialValue: value?.toString(),
      decoration: InputDecoration(
        labelText: field.label,
        hintText: field.placeholder,
        errorText: error,
        border: const OutlineInputBorder(),
        alignLabelWithHint: true,
      ),
      minLines: minLines,
      maxLines: maxLines,
      textCapitalization: TextCapitalization.sentences,
      onChanged: (value) => onChanged(value),
      validator: error != null ? (_) => error : null,
    );
  }
}

