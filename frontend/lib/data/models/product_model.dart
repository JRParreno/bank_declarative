import '../../domain/entities/product_entity.dart';

/// Product model - Data layer
/// Extends ProductEntity and handles JSON serialization
class ProductModel extends ProductEntity {
  const ProductModel({
    required super.productId,
    required super.productName,
    required super.description,
    required super.steps,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? '',
      description: json['description']?.toString(),
      steps: (json['steps'] as List<dynamic>?)
              ?.map((step) {
                if (step is Map<String, dynamic>) {
                  return StepModel.fromJson(step);
                }
                return null;
              })
              .whereType<StepModel>()
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'product_id': productId,
      'product_name': productName,
      'description': description,
      'steps': steps.map((step) => (step as StepModel).toJson()).toList(),
    };
  }
}

/// Step model - Data layer
class StepModel extends StepEntity {
  const StepModel({
    required super.stepId,
    required super.stepName,
    required super.order,
    required super.isRequired,
    super.conditionFieldId,
    super.conditionValue,
    super.formId,
  });

  factory StepModel.fromJson(Map<String, dynamic> json) {
    return StepModel(
      stepId: json['step_id']?.toString() ?? '',
      stepName: json['step_name']?.toString() ?? '',
      order: _parseInt(json['order']),
      isRequired: json['is_required'] as bool? ?? true,
      conditionFieldId: json['condition_field_id']?.toString(),
      conditionValue: json['condition_value']?.toString(),
      formId: json['form_id']?.toString(),
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is String) return int.tryParse(value) ?? 0;
    if (value is double) return value.toInt();
    return 0;
  }

  Map<String, dynamic> toJson() {
    return {
      'step_id': stepId,
      'step_name': stepName,
      'order': order,
      'is_required': isRequired,
      if (conditionFieldId != null) 'condition_field_id': conditionFieldId,
      if (conditionValue != null) 'condition_value': conditionValue,
    };
  }
}

