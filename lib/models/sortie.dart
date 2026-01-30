import 'package:my_project/models/dtos/get/lot_dto.dart';
import 'package:my_project/models/prestation.dart';

class Sortie {
  String id;
  String marketId;
  String marketName;
  String marketNumber;
  String programedDate;
  int visitNumber;
  String workStateValue;
  String workRateValue;
  double progressRate;

  // Délais et dates d'exécution
  String? delayExecuteDay;
  String? prevStartDate;
  String? dateEffectStart;

  DateTime currentDate = DateTime.now().toLocal();
  bool isValidated = false;
  bool isPriceListIsValidated = false;

  // Listes pour OrdinaryVisit
  List<Map<String, dynamic>> objects = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> recommendations = <Map<String, dynamic>>[];
  List<Map<String, dynamic>> constats = <Map<String, dynamic>>[];

  // Bordereau des prix pour TakeAttachment
  List<Prestation> cardItemsPrestations = [];

  // Photos liées à la sortie
  List<String> photos = [];

  Sortie({
    this.id = '',
    this.marketId = '',
    this.marketName = '',
    this.marketNumber = '',
    this.programedDate = '',
    this.visitNumber = 0,
    this.progressRate = 0.0,
    this.workStateValue = '',
    this.workRateValue = '',
    this.delayExecuteDay,
    this.prevStartDate,
    this.dateEffectStart,
    this.cardItemsPrestations = const [],
  });

  void clear() {
    id = '';
    marketId = '';
    marketName = '';
    marketNumber = '';
    programedDate = '';
    visitNumber = 0;
    workStateValue = '';
    workRateValue = '';
    progressRate = 0.0;
    delayExecuteDay = null;
    prevStartDate = null;
    dateEffectStart = null;
    currentDate = DateTime.now().toLocal();
    isValidated = false;
    isPriceListIsValidated = false;

    objects.clear();
    recommendations.clear();
    constats.clear();
    cardItemsPrestations.clear();
    photos.clear();
  }

  void setLot(LotDto lot) {
    marketId = lot.id;
    marketName = lot.titled;
    marketNumber = lot.numbMarch;
    delayExecuteDay = lot.delayExecuteDay?.toString();
    prevStartDate = lot.prevStartDate;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'marketId': marketId,
      'marketName': marketName,
      'marketNumber': marketNumber,
      'programedDate': programedDate,
      'visitNumber': visitNumber,
      'workStateValue': workStateValue,
      'workRateValue': workRateValue,
      'progressRate': progressRate,
      'delayExecuteDay': delayExecuteDay,
      'prevStartDate': prevStartDate,
      'dateEffectStart': dateEffectStart,
      'currentDate': currentDate.toIso8601String(),
      'isValidated': isValidated,
      'isPriceListIsValidated': isPriceListIsValidated,
      'objects': objects,
      'recommendations': recommendations,
      'constats': constats,
      'cardItemsPrestations':
          cardItemsPrestations.map((p) => p.toJson()).toList(),
      'photos': photos,
    };
  }

  factory Sortie.fromJson(Map<String, dynamic> json) {
    // HELPER: Safely parse progressRate
    double safeProgress(dynamic val) {
      if (val == null) return 0.0;
      if (val is int) return val.toDouble();
      if (val is double) return val;
      return double.tryParse(val.toString()) ?? 0.0;
    }

    var lot = json['lotDto'];
    String mId = lot != null ? (lot['id'] ?? '') : '';
    String mName = lot != null ? (lot['titled'] ?? '') : '';
    String mNum = lot != null ? (lot['numbMarch']?.toString() ?? '') : '';

    return Sortie(
      id: json['id'] ?? '',
      marketId: mId,
      marketName: mName,
      marketNumber: mNum,

      programedDate: json['planningDate'] != null
          ? json['planningDate'].toString().split('T').first
          : '',

      visitNumber: json['visitNumber'] ?? 0,
      progressRate: safeProgress(json['progressRate']),
      workStateValue: json['siteState'] ?? '',
      workRateValue: json['workRate'] ?? '',

      delayExecuteDay: json['delayExecuteDay']?.toString(),
      prevStartDate: json['prevStartDate']?.toString(),
      dateEffectStart: json['dateEffectStart']?.toString(),

      // --- FIX: Manually Map the Prestations (as the old code did) ---
      cardItemsPrestations:
          (json['priceSchedulePhaseS'] as List<dynamic>?)?.map((e) {
                final map = e as Map<String, dynamic>;
                return Prestation(
                  id: map['id'] ?? '',
                  // MAP serviceDescription -> label
                  label: map['serviceDescription'] ?? '',
                  // HANDLE nested quantityConsumedlast
                  initialQuantity: (map['quantity'] ?? 0).toDouble(),
                  quantityConsumed: map['quantityConsumedlast'] == null
                      ? 0.0
                      : (map['quantityConsumedlast']['quantityConsumed'] ?? 0)
                          .toDouble(),
                  unit: map['unit'] ?? '',
                );
              }).toList() ??
              [],
    )
      ..photos = (json['attachedDocument'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          []
      ..objects = List<Map<String, dynamic>>.from(json['objects'] ?? [])
      ..recommendations =
          List<Map<String, dynamic>>.from(json['recommendations'] ?? [])
      ..constats = List<Map<String, dynamic>>.from(json['constats'] ?? [])
      ..isValidated = json['validate'] ?? false;
  }
}
