import '../../domain/entities/product_entity.dart';

/// Product DTO - Presentation layer
/// Used by BLoC states and UI widgets
class ProductDto {
  final String productId;
  final String productName;
  final String? description;
  final List<StepDto> steps;

  const ProductDto({
    required this.productId,
    required this.productName,
    this.description,
    required this.steps,
  });

  /// Convert Entity to DTO
  factory ProductDto.fromEntity(ProductEntity entity) {
    return ProductDto(
      productId: entity.productId,
      productName: entity.productName,
      description: entity.description,
      steps: entity.steps.map((step) => StepDto.fromEntity(step)).toList(),
    );
  }

  /// Convert DTO to Entity (if needed for business logic)
  ProductEntity toEntity() {
    return ProductEntity(
      productId: productId,
      productName: productName,
      description: description,
      steps: steps.map((dto) => dto.toEntity()).toList(),
    );
  }
}

/// Step DTO - Presentation layer
class StepDto {
  final String stepId;
  final String stepName;
  final int order;
  final bool isRequired;
  final String? conditionFieldId;
  final String? conditionValue;
  final String? formId;

  const StepDto({
    required this.stepId,
    required this.stepName,
    required this.order,
    required this.isRequired,
    this.conditionFieldId,
    this.conditionValue,
    this.formId,
  });

  factory StepDto.fromEntity(StepEntity entity) {
    return StepDto(
      stepId: entity.stepId,
      stepName: entity.stepName,
      order: entity.order,
      isRequired: entity.isRequired,
      conditionFieldId: entity.conditionFieldId,
      conditionValue: entity.conditionValue,
      formId: entity.formId,
    );
  }

  StepEntity toEntity() {
    return StepEntity(
      stepId: stepId,
      stepName: stepName,
      order: order,
      isRequired: isRequired,
      conditionFieldId: conditionFieldId,
      conditionValue: conditionValue,
    );
  }
}

