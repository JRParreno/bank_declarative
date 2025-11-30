import '../../domain/entities/lov_entity.dart';

/// LOV Option DTO - Presentation layer
class LovOptionDto {
  final String value;
  final String label;

  const LovOptionDto({
    required this.value,
    required this.label,
  });

  factory LovOptionDto.fromEntity(LovOptionEntity entity) {
    return LovOptionDto(
      value: entity.value,
      label: entity.label,
    );
  }
}

