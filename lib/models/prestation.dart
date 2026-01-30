import 'package:flutter/widgets.dart';

class Prestation {
  String id;
  String label;
  String sortieId;

  // Quantities
  double initialQuantity;
  double quantityConsumed;
  String unit;

  // UI State
  bool isExpanded;
  bool isValidate;
  TextEditingController controller;

  Prestation({
    this.id = '',
    this.label = '',
    this.sortieId = '',
    this.initialQuantity = 0.0,
    this.quantityConsumed = 0.0,
    this.unit = '',
    this.isExpanded = false,
    this.isValidate = false,
    TextEditingController? controller,
  }) : controller = controller ?? TextEditingController();

  double get remainingQuantity => initialQuantity - quantityConsumed;

  bool addToQuantityConsumed(double newQuantity) {
    if (newQuantity > remainingQuantity) return false;
    quantityConsumed += newQuantity;
    return true;
  }

  void setSortieId(String sortieId) {
    this.sortieId = sortieId;
  }

  /// Création depuis JSON
  factory Prestation.fromJson(Map<String, dynamic> json) {
    return Prestation(
      id: json['priceScheduleId'] ?? '',
      label: json['priceSchedule']?['serviceDescription'] ?? '',
      initialQuantity: (json['priceSchedule']?['quantity'] ?? 0.0).toDouble(),
      quantityConsumed: (json['quantityConsumed'] ?? 0.0).toDouble(),
      unit: json['priceSchedule']?['unit'] ?? '',
    );
  }

  /// Conversion en JSON
  Map<String, dynamic> toJson() {
    return {
      'priceScheduleId': id,
      'priceSchedule': {
        'serviceDescription': label,
        'quantity': initialQuantity,
        'unit': unit,
      },
      'quantityConsumed': quantityConsumed,
      'sortieId': sortieId,
      'isExpanded': isExpanded,
      'isValidate': isValidate,
    };
  }
}
