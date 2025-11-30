import 'package:flutter/material.dart';
import '../../../../data/dto/form_dto.dart';
import '../../../../core/bloc_service_locator.dart';
import '../../../../data/repositories/lov_repository.dart';
import '../../../../data/dto/lov_dto.dart';

/// Radio Field Renderer - Renders radio button groups
class RadioFieldRenderer extends StatefulWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Map<String, dynamic> formValues;
  final Function(dynamic) onChanged;

  const RadioFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.formValues,
    required this.onChanged,
  });

  @override
  State<RadioFieldRenderer> createState() => _RadioFieldRendererState();
}

class _RadioFieldRendererState extends State<RadioFieldRenderer> {
  List<LovOptionDto> _options = [];
  bool _isLoading = false;
  late final LovRepository _lovRepository;

  @override
  void initState() {
    super.initState();
    _lovRepository = getIt<LovRepository>();
    _loadOptions();
  }

  @override
  void didUpdateWidget(RadioFieldRenderer oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Reload if dependencies changed
    final lovConfig = widget.field.uiConfig?['lov_config'] as Map<String, dynamic>?;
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
    final lovConfig = widget.field.uiConfig?['lov_config'] as Map<String, dynamic>?;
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
          });
          return;
        }
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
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
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.field.label, style: Theme.of(context).textTheme.titleSmall),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              widget.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        if (_isLoading)
          const Padding(
            padding: EdgeInsets.all(8.0),
            child: CircularProgressIndicator(),
          )
        else
          ..._options.map((option) {
            return RadioListTile<dynamic>(
              title: Text(option.label),
              value: option.value,
              groupValue: widget.value,
              onChanged: _isLoading ? null : (newValue) => widget.onChanged(newValue),
            );
          }),
      ],
    );
  }
}
