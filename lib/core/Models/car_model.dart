import 'dart:io';

import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/spar_parts_model.dart';

class CarModel {
  final String brandName;
  final String chassisNum;
  final List<File> imagesPaths;
  final String color;
  final NumOfSeats numOfSeats;
  final String model;
  final String modelYear;

  CarModel({
    required this.color,
    required this.chassisNum,
    required this.imagesPaths,
    required this.numOfSeats,
    required this.modelYear,
    required this.brandName,
    required this.model,
  });
}

class CompanyCarModel extends CarModel {
  String id = '';
  double rentPricePerDay;
  final double? carRate;
  final int reviewsCount;
  final bool isAvailable;
  final double speedKmh;
  final double rangeKmPerCharge;
  final String? assetImagePath;
  final String? imageUrl;
  final List<String> problems;

  CompanyCarModel({
    String? id,
    this.carRate,
    this.reviewsCount = 0,
    required this.rentPricePerDay,
    required this.isAvailable,
    this.speedKmh = 40,
    this.rangeKmPerCharge = 80,
    this.assetImagePath,
    this.imageUrl,
    List<String>? problems,
    required super.color,
    required super.chassisNum,
    required super.imagesPaths,
    required super.numOfSeats,
    required super.modelYear,
    required super.brandName,
    required super.model,
  }) : problems = problems ?? [] {
    if (id != null && id.trim().isNotEmpty) {
      this.id = id.trim();
    } else {
      genCarID();
    }
  }

  int get seatsCount => numOfSeats == NumOfSeats.f4 ? 4 : 6;

  String get displayName => '$brandName $model';

  void genCarID() {
    String safeSlice(String input, int length) {
      final cleaned = input.trim().toUpperCase().replaceAll(' ', '');
      if (cleaned.isEmpty) return 'X' * length;
      if (cleaned.length >= length) return cleaned.substring(0, length);
      return cleaned.padRight(length, 'X');
    }

    final seatDigit = numOfSeats == NumOfSeats.f4 ? '4' : '6';
    id =
        '${safeSlice(brandName, 2)}'
        '${safeSlice(model, 1)}'
        '$seatDigit'
        '${safeSlice(color, 1)}'
        '${safeSlice(chassisNum, 3)}';
  }

  CompanyCarModel copyWith({
    String? id,
    double? rentPricePerDay,
    double? carRate,
    int? reviewsCount,
    bool? isAvailable,
    double? speedKmh,
    double? rangeKmPerCharge,
    String? assetImagePath,
    String? imageUrl,
    List<String>? problems,
    String? color,
    String? chassisNum,
    List<File>? imagesPaths,
    NumOfSeats? numOfSeats,
    String? modelYear,
    String? brandName,
    String? model,
  }) {
    return CompanyCarModel(
      id: id ?? this.id,
      carRate: carRate ?? this.carRate,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      rentPricePerDay: rentPricePerDay ?? this.rentPricePerDay,
      isAvailable: isAvailable ?? this.isAvailable,
      speedKmh: speedKmh ?? this.speedKmh,
      rangeKmPerCharge: rangeKmPerCharge ?? this.rangeKmPerCharge,
      assetImagePath: assetImagePath ?? this.assetImagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      problems: problems ?? List<String>.from(this.problems),
      color: color ?? this.color,
      chassisNum: chassisNum ?? this.chassisNum,
      imagesPaths: imagesPaths ?? this.imagesPaths,
      numOfSeats: numOfSeats ?? this.numOfSeats,
      modelYear: modelYear ?? this.modelYear,
      brandName: brandName ?? this.brandName,
      model: model ?? this.model,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'brand_name': brandName,
      'model': model,
      'model_year': modelYear,
      'color': color,
      'chassis_num': chassisNum,
      'num_of_seats': seatsCount,
      'rent_price_per_day': rentPricePerDay,
      'speed_kmh': speedKmh,
      'range_km_per_charge': rangeKmPerCharge,
      'rating': carRate,
      'reviews_count': reviewsCount,
      'is_available': isAvailable,
      'image_url': imageUrl,
      'asset_image_path': assetImagePath,
      'problems': problems,
    };
  }

  factory CompanyCarModel.fromJson(Map<String, dynamic> json) {
    final rawSeats = json['num_of_seats'];
    final seats =
        (rawSeats == 6 || rawSeats == '6' || rawSeats == 's6')
            ? NumOfSeats.s6
            : NumOfSeats.f4;
    return CompanyCarModel(
      id: json['id']?.toString(),
      brandName: json['brand_name']?.toString() ?? '',
      model: json['model']?.toString() ?? '',
      modelYear: json['model_year']?.toString() ?? '',
      color: json['color']?.toString() ?? '',
      chassisNum: json['chassis_num']?.toString() ?? '',
      numOfSeats: seats,
      rentPricePerDay: (json['rent_price_per_day'] as num?)?.toDouble() ?? 0,
      speedKmh: (json['speed_kmh'] as num?)?.toDouble() ?? 40,
      rangeKmPerCharge: (json['range_km_per_charge'] as num?)?.toDouble() ?? 80,
      carRate: (json['rating'] as num?)?.toDouble(),
      reviewsCount: (json['reviews_count'] as num?)?.toInt() ?? 0,
      isAvailable: json['is_available'] as bool? ?? true,
      imageUrl: json['image_url']?.toString(),
      assetImagePath: json['asset_image_path']?.toString(),
      problems:
          (json['problems'] as List?)?.map((e) => e.toString()).toList() ?? [],
      imagesPaths: const [],
    );
  }
}

class CustomerCarModel extends CarModel {
  final bool? isUnderMaintenance;
  DateTime? lastMaintenanceDate;
  final List fixinfHistiry;
  final List<String> carEquipment;
  final double km;
  final String ownerName;
  final String ownerAddress;
  final List<SparPartsModel> sparParts;

  CustomerCarModel({
    this.lastMaintenanceDate,
    required this.isUnderMaintenance,
    required this.carEquipment,
    required this.km,
    required this.fixinfHistiry,
    required this.ownerName,
    required this.ownerAddress,
    required this.sparParts,
    required super.chassisNum,
    required super.imagesPaths,
    required super.numOfSeats,
    required super.modelYear,
    required super.color,
    required super.brandName,
    required super.model,
  });
}
