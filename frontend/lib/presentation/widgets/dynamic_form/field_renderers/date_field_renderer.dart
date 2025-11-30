import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../data/dto/form_dto.dart';

/// Date Field Renderer - Renders date picker fields
class DateFieldRenderer extends StatefulWidget {
  final FieldDto field;
  final dynamic value;
  final String? error;
  final Function(dynamic) onChanged;

  const DateFieldRenderer({
    super.key,
    required this.field,
    this.value,
    this.error,
    required this.onChanged,
  });

  @override
  State<DateFieldRenderer> createState() => _DateFieldRendererState();
}

class _DateFieldRendererState extends State<DateFieldRenderer> {
  DateTime? _selectedDate;
  final TextEditingController _controller = TextEditingController();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    if (widget.value is DateTime) {
      _selectedDate = widget.value as DateTime;
      _controller.text = _dateFormat.format(_selectedDate!);
    } else if (widget.value is String) {
      try {
        _selectedDate = DateTime.parse(widget.value as String);
        _controller.text = _dateFormat.format(_selectedDate!);
      } catch (e) {
        // Invalid date string
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _controller.text = _dateFormat.format(picked);
      });
      widget.onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: widget.field.label,
          hintText: widget.field.placeholder ?? 'Select date',
          errorText: widget.error,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          _controller.text.isEmpty
              ? (widget.field.placeholder ?? 'Select date')
              : _controller.text,
          style: TextStyle(
            color: _controller.text.isEmpty ? Colors.grey : Colors.black,
          ),
        ),
      ),
    );
  }
}

