import 'package:flutter/material.dart';
import '../../../../data/dto/form_dto.dart';
import '../../../../core/bloc_service_locator.dart';
import '../../../../data/repositories/lov_repository.dart';
import '../../../../data/dto/lov_dto.dart';

/// Dropdown Field Renderer - Renders dropdown fields with LOV support
class DropdownFieldRenderer extends StatefulWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Map<String, dynamic> formValues;
  final Function(dynamic) onChanged;

  const DropdownFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.formValues,
    required this.onChanged,
  });

  @override
  State<DropdownFieldRenderer> createState() => _DropdownFieldRendererState();
}

class _DropdownFieldRendererState extends State<DropdownFieldRenderer> {
  List<LovOptionDto> _options = [];
  bool _isLoading = false;
  String? _loadError;
  late final LovRepository _lovRepository;

  @override
  void initState() {
    super.initState();
    _lovRepository = getIt<LovRepository>();
    _loadOptions();
  }

  @override
  void didUpdateWidget(DropdownFieldRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Reload options if dependencies changed
    final lovConfig =
        widget.field.uiConfig?['lov_config'] as Map<String, dynamic>?;
    if (lovConfig != null) {
      final dependencies = lovConfig['dependencies'] as List<dynamic>?;
      if (dependencies != null) {
        for (final dep in dependencies) {
          final depFieldId = dep['field_id'] as String?;
          if (depFieldId != null &&
              widget.formValues.containsKey(depFieldId) &&
              !oldWidget.formValues.containsKey(depFieldId)) {
            _loadOptions();
            break;
          }
        }
      }
    }
  }

  Future<void> _loadOptions() async {
    final lovConfig =
        widget.field.uiConfig?['lov_config'] as Map<String, dynamic>?;
    if (lovConfig == null) return;

    // Check dependencies
    final dependencies = lovConfig['dependencies'] as List<dynamic>?;
    if (dependencies != null) {
      for (final dep in dependencies) {
        final depFieldId = dep['field_id'] as String?;
        final required = dep['required'] as bool? ?? false;
        if (required && !widget.formValues.containsKey(depFieldId)) {
          setState(() {
            _options = [];
            _loadError = null;
          });
          return; // Don't load until dependency is satisfied
        }
      }
    }

    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      // TODO: Implement LOV repository and fetch options
      // For now, use mock data or static options
      final endpoint = lovConfig['endpoint'] as String?;
      if (endpoint != null) {
        // Build query params from dependencies
        final queryParams = <String, dynamic>{};
        if (dependencies != null) {
          for (final dep in dependencies) {
            final depFieldId = dep['field_id'] as String?;
            final paramName = dep['param_name'] as String?;
            if (depFieldId != null &&
                paramName != null &&
                widget.formValues.containsKey(depFieldId)) {
              queryParams[paramName] = widget.formValues[depFieldId];
            }
          }
        }

        // Fetch from LOV repository
        final entities = await _lovRepository.getLovOptions(endpoint, queryParams);
        final options = entities.map((e) => LovOptionDto.fromEntity(e)).toList();

        setState(() {
          _options = options;
          _isLoading = false;
        });
      } else {
        setState(() {
          _options = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _loadError = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<dynamic>(
      value: widget.value,
      decoration: InputDecoration(
        labelText: widget.field.label,
        hintText: widget.field.placeholder,
        errorText: widget.error ?? _loadError,
        border: const OutlineInputBorder(),
      ),
      items: _options.map((option) {
        return DropdownMenuItem(
          value: option.value,
          child: Text(option.label),
        );
      }).toList(),
      onChanged: _isLoading ? null : (value) => widget.onChanged(value),
      isExpanded: true,
    );
  }
}
