import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

class RentalProblemReport {
  final String id;
  final String description;
  final DateTime reportedAt;
  final bool resolved;

  const RentalProblemReport({
    required this.id,
    required this.description,
    required this.reportedAt,
    this.resolved = false,
  });

  RentalProblemReport copyWith({
    String? id,
    String? description,
    DateTime? reportedAt,
    bool? resolved,
  }) {
    return RentalProblemReport(
      id: id ?? this.id,
      description: description ?? this.description,
      reportedAt: reportedAt ?? this.reportedAt,
      resolved: resolved ?? this.resolved,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'description': description,
    'reported_at': reportedAt.toIso8601String(),
    'resolved': resolved,
  };

  factory RentalProblemReport.fromJson(Map<String, dynamic> json) {
    return RentalProblemReport(
      id: json['id']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      reportedAt:
          DateTime.tryParse(json['reported_at']?.toString() ?? '') ??
          DateTime.now(),
      resolved: json['resolved'] as bool? ?? false,
    );
  }
}

class RentServiceModel {
  final String id;
  final CompanyCarModel car;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final String location;
  final double? latitude;
  final double? longitude;
  final DateTime comingDate;
  final DateTime startDate;
  final DateTime endDate;
  final String pickupTime;
  final String paymentMethod;
  final ServiceRequestStatus status;
  final String confirmationCode;
  final double pricePerDay;
  final String? notes;
  final String? rejectionReason;
  final List<RentalProblemReport> problemReports;
  final double? userRating;
  final String? userReviewComment;
  final bool createdBySupport;
  final DateTime createdAt;

  const RentServiceModel({
    required this.id,
    required this.car,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.location,
    this.latitude,
    this.longitude,
    required this.comingDate,
    required this.startDate,
    required this.endDate,
    required this.pickupTime,
    this.paymentMethod = 'Cash',
    this.status = ServiceRequestStatus.pending,
    required this.confirmationCode,
    required this.pricePerDay,
    this.notes,
    this.rejectionReason,
    this.problemReports = const [],
    this.userRating,
    this.userReviewComment,
    this.createdBySupport = false,
    required this.createdAt,
  });

  int get totalDays {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(start).inDays;
    return diff < 1 ? 1 : diff;
  }

  double get totalCost => pricePerDay * totalDays;

  int get remainingDays {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(today).inDays;
    return diff < 0 ? 0 : diff;
  }

  bool get canCancel => status == ServiceRequestStatus.pending;

  bool get canReportProblem =>
      status == ServiceRequestStatus.inService ||
      status == ServiceRequestStatus.approved;

  bool get canRate =>
      status == ServiceRequestStatus.completed && userRating == null;

  RentServiceModel copyWith({
    String? id,
    CompanyCarModel? car,
    String? customerId,
    String? customerName,
    String? customerPhone,
    String? location,
    double? latitude,
    double? longitude,
    DateTime? comingDate,
    DateTime? startDate,
    DateTime? endDate,
    String? pickupTime,
    String? paymentMethod,
    ServiceRequestStatus? status,
    String? confirmationCode,
    double? pricePerDay,
    String? notes,
    String? rejectionReason,
    List<RentalProblemReport>? problemReports,
    double? userRating,
    String? userReviewComment,
    bool? createdBySupport,
    DateTime? createdAt,
  }) {
    return RentServiceModel(
      id: id ?? this.id,
      car: car ?? this.car,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      location: location ?? this.location,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      comingDate: comingDate ?? this.comingDate,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      pickupTime: pickupTime ?? this.pickupTime,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      confirmationCode: confirmationCode ?? this.confirmationCode,
      pricePerDay: pricePerDay ?? this.pricePerDay,
      notes: notes ?? this.notes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      problemReports: problemReports ?? List.from(this.problemReports),
      userRating: userRating ?? this.userRating,
      userReviewComment: userReviewComment ?? this.userReviewComment,
      createdBySupport: createdBySupport ?? this.createdBySupport,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'car': car.toJson(),
      'car_id': car.id,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'location': location,
      'latitude': latitude,
      'longitude': longitude,
      'coming_date': comingDate.toIso8601String(),
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'pickup_time': pickupTime,
      'payment_method': paymentMethod,
      'status': status.apiValue,
      'confirmation_code': confirmationCode,
      'price_per_day': pricePerDay,
      'total_days': totalDays,
      'total_cost': totalCost,
      'notes': notes,
      'rejection_reason': rejectionReason,
      'problem_reports': problemReports.map((e) => e.toJson()).toList(),
      'user_rating': userRating,
      'user_review_comment': userReviewComment,
      'created_by_support': createdBySupport,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory RentServiceModel.fromJson(Map<String, dynamic> json) {
    final carJson = json['car'];
    return RentServiceModel(
      id: json['id']?.toString() ?? '',
      car:
          carJson is Map<String, dynamic>
              ? CompanyCarModel.fromJson(carJson)
              : CompanyCarModel(
                id: json['car_id']?.toString() ?? 'CAR-000',
                brandName: 'Golf',
                model: 'Cart',
                modelYear: '',
                color: '',
                chassisNum: '000',
                numOfSeats: (json['num_of_seats'] == 6) ? _s6 : _f4,
                rentPricePerDay:
                    (json['price_per_day'] as num?)?.toDouble() ?? 0,
                isAvailable: true,
                imagesPaths: const [],
              ),
      customerId: json['customer_id']?.toString() ?? '',
      customerName: json['customer_name']?.toString() ?? '',
      customerPhone: json['customer_phone']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      comingDate:
          DateTime.tryParse(json['coming_date']?.toString() ?? '') ??
          DateTime.now(),
      startDate:
          DateTime.tryParse(json['start_date']?.toString() ?? '') ??
          DateTime.now(),
      endDate:
          DateTime.tryParse(json['end_date']?.toString() ?? '') ??
          DateTime.now().add(const Duration(days: 1)),
      pickupTime: json['pickup_time']?.toString() ?? '9:00 AM',
      paymentMethod: json['payment_method']?.toString() ?? 'Cash',
      status: ServiceRequestStatus.fromApi(json['status']?.toString()),
      confirmationCode: json['confirmation_code']?.toString() ?? '',
      pricePerDay: (json['price_per_day'] as num?)?.toDouble() ?? 0,
      notes: json['notes']?.toString(),
      rejectionReason: json['rejection_reason']?.toString(),
      problemReports:
          (json['problem_reports'] as List?)
              ?.whereType<Map<String, dynamic>>()
              .map(RentalProblemReport.fromJson)
              .toList() ??
          const [],
      userRating: (json['user_rating'] as num?)?.toDouble(),
      userReviewComment: json['user_review_comment']?.toString(),
      createdBySupport: json['created_by_support'] as bool? ?? false,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

final _f4 = CompanyCarModel.fromJson(const {'num_of_seats': 4}).numOfSeats;
final _s6 = CompanyCarModel.fromJson(const {'num_of_seats': 6}).numOfSeats;

class RentAnalyticsSummary {
  final int totalBookings;
  final int pendingCount;
  final int approvedCount;
  final int inServiceCount;
  final int completedCount;
  final int rejectedCount;
  final int cancelledCount;
  final int fourSeatActiveCount;
  final int sixSeatActiveCount;
  final int totalFleetCars;
  final int availableFleetCars;
  final double averageRentalDays;
  final double totalRevenue;
  final double averageRating;

  const RentAnalyticsSummary({
    required this.totalBookings,
    required this.pendingCount,
    required this.approvedCount,
    required this.inServiceCount,
    required this.completedCount,
    required this.rejectedCount,
    required this.cancelledCount,
    required this.fourSeatActiveCount,
    required this.sixSeatActiveCount,
    required this.totalFleetCars,
    required this.availableFleetCars,
    required this.averageRentalDays,
    required this.totalRevenue,
    required this.averageRating,
  });

  int get activeRequestsCount => pendingCount + approvedCount + inServiceCount;
}
