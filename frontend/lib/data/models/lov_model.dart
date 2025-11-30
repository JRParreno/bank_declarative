import '../../domain/entities/lov_entity.dart';

/// LOV Option model - Data layer
class LovOptionModel extends LovOptionEntity {
  const LovOptionModel({
    required super.value,
    required super.label,
  });

  factory LovOptionModel.fromJson(Map<String, dynamic> json) {
    // Handle different field names based on LOV type
    String value = '';
    String label = '';
    
    if (json['value'] != null && json['label'] != null) {
      // Standard format
      value = json['value'].toString();
      label = json['label'].toString();
    } else if (json['city_code'] != null && json['city_name'] != null) {
      // City format
      value = json['city_code'].toString();
      label = json['city_name'].toString();
    } else if (json['barangay_code'] != null && json['barangay_name'] != null) {
      // Barangay format
      value = json['barangay_code'].toString();
      label = json['barangay_name'].toString();
    } else if (json['region_code'] != null && json['region_name'] != null) {
      // Region format
      value = json['region_code'].toString();
      label = json['region_name'].toString();
    } else {
      // Fallback to any available fields
      value = json.values.first?.toString() ?? '';
      label = json.values.length > 1 ? json.values.elementAt(1)?.toString() ?? value : value;
    }
    
    return LovOptionModel(
      value: value,
      label: label,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
    };
  }
}

