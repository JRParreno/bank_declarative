import 'package:flutter/material.dart';
import '../../../data/dto/form_dto.dart';
import 'field_renderers/field_renderer_factory.dart';
import 'form_validator.dart';

/// Dynamic Form Widget - Renders forms based on configuration
class DynamicFormWidget extends StatefulWidget {
  final FormDto form;
  final Map<String, dynamic> initialValues;
  final Function(Map<String, dynamic>)? onChanged;
  final Function(Map<String, dynamic>, Map<String, String>)? onValidated;

  const DynamicFormWidget({
    super.key,
    required this.form,
    this.initialValues = const {},
    this.onChanged,
    this.onValidated,
  });

  @override
  State<DynamicFormWidget> createState() => DynamicFormWidgetState();
}

/// State class for DynamicFormWidget to expose validation methods
class DynamicFormWidgetState extends State<DynamicFormWidget> {
  final Map<String, dynamic> _formValues = {};
  final Map<String, String> _fieldErrors = {};
  final Map<String, GlobalKey<FormFieldState>> _fieldKeys = {};
  final FormValidator _validator = FormValidator();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _formValues.addAll(widget.initialValues);
    _initializeFieldKeys();
  }

  @override
  void didUpdateWidget(DynamicFormWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValues != oldWidget.initialValues) {
      _formValues.clear();
      _formValues.addAll(widget.initialValues);
    }
  }

  void _initializeFieldKeys() {
    for (final field in widget.form.fields) {
      _fieldKeys[field.fieldId] = GlobalKey<FormFieldState>();
    }
  }

  void _onFieldChanged(String fieldId, dynamic value) {
    setState(() {
      _formValues[fieldId] = value;
      _fieldErrors.remove(fieldId); // Clear error on change

      // Handle dependencies - reset dependent fields
      for (final field in widget.form.fields) {
        final hasDependency =
            field.dependencies?.any((dep) => dep.fieldId == fieldId) ?? false;
        if (hasDependency) {
          final dependency = field.dependencies!.firstWhere(
            (dep) => dep.fieldId == fieldId,
          );
          if (dependency.action == 'reset_on_change') {
            _formValues.remove(field.fieldId);
          }
        }
      }
    });

    // Validate field
    _validateField(fieldId);

    // Notify parent
    widget.onChanged?.call(Map<String, dynamic>.from(_formValues));

    // Validate all fields and notify
    _validateAllFields();
  }

  void _validateField(String fieldId) {
    final field = widget.form.fields.firstWhere((f) => f.fieldId == fieldId);
    final value = _formValues[fieldId];
    final error = _validator.validateField(field, value, _formValues);

    setState(() {
      if (error != null) {
        _fieldErrors[fieldId] = error;
      } else {
        _fieldErrors.remove(fieldId);
      }
    });
  }

  void _validateAllFields() {
    final errors = <String, String>{};

    for (final field in widget.form.fields) {
      final value = _formValues[field.fieldId];
      final error = _validator.validateField(field, value, _formValues);
      if (error != null) {
        errors[field.fieldId] = error;
      }
    }

    setState(() {
      _fieldErrors.clear();
      _fieldErrors.addAll(errors);
    });

    widget.onValidated?.call(Map<String, dynamic>.from(_formValues), errors);
  }

  bool validate() {
    // First, trigger validation on all FormField widgets (like checkbox)
    // This must be done first to get the current state of FormFields
    final formValid = _formKey.currentState?.validate() ?? true;
    
    // Also manually validate each field key to ensure FormField validators run
    // This is especially important for checkboxes which use FormField<bool>
    for (final field in widget.form.fields) {
      final fieldKey = _fieldKeys[field.fieldId];
      if (fieldKey?.currentState != null) {
        final fieldState = fieldKey!.currentState!;
        // Get the current value from FormField state (important for checkboxes)
        final currentValue = fieldState.value;
        // Update _formValues with the current FormField value
        // For checkboxes, we need to capture both true and false values
        if (currentValue != _formValues[field.fieldId]) {
          _formValues[field.fieldId] = currentValue;
        }
        // Trigger validation on this FormField
        fieldState.validate();
      }
    }
    
    // Then validate all fields using FormValidator (for custom validation)
    _validateAllFields();
    
    // Re-validate form after updating values
    final formValidAfter = _formKey.currentState?.validate() ?? true;
    
    // Return true only if both custom validations and FormField validations pass
    return _fieldErrors.isEmpty && formValid && formValidAfter;
  }

  Map<String, dynamic> getFormValues() {
    // Before returning, sync FormField values with _formValues
    // This ensures checkbox values (true/false) are captured correctly
    for (final field in widget.form.fields) {
      final fieldKey = _fieldKeys[field.fieldId];
      if (fieldKey?.currentState != null) {
        final fieldState = fieldKey!.currentState!;
        final currentValue = fieldState.value;
        // For checkboxes, value can be false (unchecked) or true (checked)
        // Both need to be captured, so we check for != instead of != null
        if (currentValue != _formValues[field.fieldId]) {
          _formValues[field.fieldId] = currentValue;
        }
      }
    }
    return Map<String, dynamic>.from(_formValues);
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.form.formDescription != null) ...[
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  widget.form.formDescription!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            ],
            ...widget.form.fields.map((field) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: FieldRendererFactory.buildField(
                  field: field,
                  value: _formValues[field.fieldId],
                  error: _fieldErrors[field.fieldId],
                  formValues: Map<String, dynamic>.from(_formValues),
                  onChanged: (value) => _onFieldChanged(field.fieldId, value),
                  key: _fieldKeys[field.fieldId],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

