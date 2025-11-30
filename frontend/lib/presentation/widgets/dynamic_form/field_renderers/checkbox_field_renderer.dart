import 'package:flutter/material.dart';
import '../../../../data/dto/form_dto.dart';

/// Checkbox Field Renderer - Renders checkbox fields
class CheckboxFieldRenderer extends StatelessWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;

  const CheckboxFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isChecked = value == true || value == 'true' || value == 1;

    return FormField<bool>(
      initialValue: isChecked,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      builder: (FormFieldState<bool> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              title: Text(field.label),
              value: state.value ?? false,
              onChanged: (bool? newValue) {
                state.didChange(newValue);
                state.validate(); // Trigger validation on change
                onChanged(newValue ?? false);
              },
              controlAffinity: ListTileControlAffinity.leading,
            ),
            if (state.hasError || error != null)
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 4),
                child: Text(
                  state.errorText ?? error ?? '',
                  style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12),
                ),
              ),
          ],
        );
      },
      validator: (value) {
        if (field.isRequired && (value == null || value == false)) {
          return error ?? '${field.label} is required';
        }
        return null;
      },
    );
  }
}

