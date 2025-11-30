/// Product entity - Domain layer
/// Pure business object with no external dependencies
class ProductEntity {
  final String productId;
  final String productName;
  final String? description;
  final List<StepEntity> steps;

  const ProductEntity({
    required this.productId,
    required this.productName,
    this.description,
    required this.steps,
  });
}

/// Step entity - Domain layer
class StepEntity {
  final String stepId;
  final String stepName;
  final int order;
  final bool isRequired;
  final String? conditionFieldId;
  final String? conditionValue;
  final String? formId;

  const StepEntity({
    required this.stepId,
    required this.stepName,
    required this.order,
    required this.isRequired,
    this.conditionFieldId,
    this.conditionValue,
    this.formId,
  });
}

