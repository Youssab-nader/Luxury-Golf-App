import 'dart:math';

import 'package:luxury_golf_app/Features/Rent/Data/rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

/// In-memory mock implementation of [RentRepository].
///
/// Shares a single instance between User and Admin screens so actions on one
/// side (booking, approving, starting, reporting, cancelling, rating, adding a
/// car) immediately reflect on the other.
class MockRentRepository implements RentRepository {
  MockRentRepository._internal() {
    _seedData();
  }

  static final MockRentRepository instance = MockRentRepository._internal();

  final List<CompanyCarModel> _cars = [];
  final List<RentServiceModel> _requests = [];
  int _nextReqSeq = 13;
  int _nextReportSeq = 4;

  void _seedData() {
    if (_cars.isNotEmpty) return;

    _cars.addAll([
      CompanyCarModel(
        id: 'CC-2024-001',
        brandName: 'Club Car',
        model: 'Onward 4-Seater',
        modelYear: '2024',
        color: 'Pearl White',
        chassisNum: 'CC4ONW20240000101',
        numOfSeats: NumOfSeats.f4,
        rentPricePerDay: 1500,
        speedKmh: 40,
        rangeKmPerCharge: 85,
        carRate: 4.9,
        reviewsCount: 67,
        isAvailable: true,
        assetImagePath: 'assets/images/rent_service_card.png',
        imagesPaths: const [],
        problems: const [],
      ),
      CompanyCarModel(
        id: 'EZ-2024-004',
        brandName: 'E-Z-GO',
        model: 'RXV Elite',
        modelYear: '2024',
        color: 'Midnight Blue',
        chassisNum: 'EZ4RXV20240000402',
        numOfSeats: NumOfSeats.f4,
        rentPricePerDay: 1350,
        speedKmh: 38,
        rangeKmPerCharge: 78,
        carRate: 4.7,
        reviewsCount: 42,
        isAvailable: true,
        assetImagePath: 'assets/images/get_started_golf_car.png',
        imagesPaths: const [],
        problems: const ['Minor tire tread wear (scheduled check)'],
      ),
      CompanyCarModel(
        id: 'YM-2023-007',
        brandName: 'Yamaha',
        model: 'Drive2 Fleet',
        modelYear: '2023',
        color: 'Silver',
        chassisNum: 'YM4DR220230000703',
        numOfSeats: NumOfSeats.f4,
        rentPricePerDay: 1200,
        speedKmh: 35,
        rangeKmPerCharge: 70,
        carRate: 4.6,
        reviewsCount: 28,
        isAvailable: false,
        assetImagePath: 'assets/images/rent_service_card.png',
        imagesPaths: const [],
        problems: const [],
      ),
      CompanyCarModel(
        id: 'CC-2025-012',
        brandName: 'Club Car',
        model: 'Precedent Limo',
        modelYear: '2025',
        color: 'Champagne Gold',
        chassisNum: 'CC6PRE20250001204',
        numOfSeats: NumOfSeats.s6,
        rentPricePerDay: 2200,
        speedKmh: 42,
        rangeKmPerCharge: 95,
        carRate: 5.0,
        reviewsCount: 54,
        isAvailable: true,
        assetImagePath: 'assets/images/get_started_golf_car.png',
        imagesPaths: const [],
        problems: const [],
      ),
      CompanyCarModel(
        id: 'WD-2024-018',
        brandName: 'Wind',
        model: 'Cruiser 6S',
        modelYear: '2024',
        color: 'Forest Green',
        chassisNum: 'WD6CRU20240001805',
        numOfSeats: NumOfSeats.s6,
        rentPricePerDay: 1950,
        speedKmh: 40,
        rangeKmPerCharge: 90,
        carRate: 4.8,
        reviewsCount: 31,
        isAvailable: true,
        assetImagePath: 'assets/images/rent_service_card.png',
        imagesPaths: const [],
        problems: const ['Headlight bulb replaced on Oct 12'],
      ),
      CompanyCarModel(
        id: 'EC-2023-021',
        brandName: 'E-Car',
        model: 'Tourer 6',
        modelYear: '2023',
        color: 'Matte Black',
        chassisNum: 'EC6TOU20230002106',
        numOfSeats: NumOfSeats.s6,
        rentPricePerDay: 1800,
        speedKmh: 36,
        rangeKmPerCharge: 82,
        carRate: 4.5,
        reviewsCount: 19,
        isAvailable: false,
        assetImagePath: 'assets/images/get_started_golf_car.png',
        imagesPaths: const [],
        problems: const ['Battery charging slow at 85%'],
      ),
    ]);

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    _requests.addAll([
      RentServiceModel(
        id: 'RNT-2026-012',
        car: _cars[3],
        customerId: 'CUST-001',
        customerName: 'Ahmed Hassan',
        customerPhone: '01012345678',
        location: 'Hacienda Bay, North Coast',
        comingDate: today.subtract(const Duration(days: 1)),
        startDate: today.subtract(const Duration(days: 1)),
        endDate: today.add(const Duration(days: 3)),
        pickupTime: '10:00 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.inService,
        confirmationCode: 'RNT30450',
        pricePerDay: _cars[3].rentPricePerDay,
        notes: 'Deliver near Gate 3 villa lobby.',
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      RentServiceModel(
        id: 'RNT-2026-011',
        car: _cars[0],
        customerId: 'CUST-001',
        customerName: 'Ahmed Hassan',
        customerPhone: '01012345678',
        location: 'Marassi, Sahel',
        comingDate: today.add(const Duration(days: 2)),
        startDate: today.add(const Duration(days: 3)),
        endDate: today.add(const Duration(days: 6)),
        pickupTime: '9:00 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.pending,
        confirmationCode: 'RNT41892',
        pricePerDay: _cars[0].rentPricePerDay,
        createdAt: today.subtract(const Duration(hours: 6)),
      ),
      RentServiceModel(
        id: 'RNT-2026-010',
        car: _cars[4],
        customerId: 'CUST-002',
        customerName: 'Sarah Mitchell',
        customerPhone: '01198765432',
        location: 'El Gouna, Abu Tig Marina',
        comingDate: today.add(const Duration(days: 1)),
        startDate: today.add(const Duration(days: 1)),
        endDate: today.add(const Duration(days: 5)),
        pickupTime: '11:00 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.approved,
        confirmationCode: 'RNT55201',
        pricePerDay: _cars[4].rentPricePerDay,
        createdBySupport: true,
        notes: 'Booked by customer support phone call.',
        createdAt: today.subtract(const Duration(days: 1)),
      ),
      RentServiceModel(
        id: 'RNT-2026-009',
        car: _cars[1],
        customerId: 'CUST-003',
        customerName: 'Omar Khaled',
        customerPhone: '01234567890',
        location: 'Palm Hills Golf Views, Sheikh Zayed',
        comingDate: today.subtract(const Duration(days: 12)),
        startDate: today.subtract(const Duration(days: 10)),
        endDate: today.subtract(const Duration(days: 6)),
        pickupTime: '8:30 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.completed,
        confirmationCode: 'RNT10293',
        pricePerDay: _cars[1].rentPricePerDay,
        problemReports: [
          RentalProblemReport(
            id: 'PRB-001',
            description: 'Small squeak in rear right brake on day 2.',
            reportedAt: today.subtract(const Duration(days: 8)),
            resolved: true,
          ),
        ],
        userRating: 4.8,
        userReviewComment: 'Super clean cart and fast delivery!',
        createdAt: today.subtract(const Duration(days: 13)),
      ),
      RentServiceModel(
        id: 'RNT-2026-008',
        car: _cars[2],
        customerId: 'CUST-001',
        customerName: 'Ahmed Hassan',
        customerPhone: '01012345678',
        location: 'Sodic West, Zayed',
        comingDate: today.subtract(const Duration(days: 20)),
        startDate: today.subtract(const Duration(days: 19)),
        endDate: today.subtract(const Duration(days: 16)),
        pickupTime: '9:30 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.completed,
        confirmationCode: 'RNT88210',
        pricePerDay: _cars[2].rentPricePerDay,
        createdAt: today.subtract(const Duration(days: 21)),
      ),
      RentServiceModel(
        id: 'RNT-2026-007',
        car: _cars[5],
        customerId: 'CUST-004',
        customerName: 'Mona Adel',
        customerPhone: '01522334455',
        location: 'Swan Lake, North Coast',
        comingDate: today.subtract(const Duration(days: 5)),
        startDate: today.subtract(const Duration(days: 4)),
        endDate: today.subtract(const Duration(days: 2)),
        pickupTime: '2:00 PM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.cancelled,
        confirmationCode: 'RNT77412',
        pricePerDay: _cars[5].rentPricePerDay,
        createdAt: today.subtract(const Duration(days: 6)),
      ),
      RentServiceModel(
        id: 'RNT-2026-006',
        car: _cars[0],
        customerId: 'CUST-005',
        customerName: 'Karim Tarek',
        customerPhone: '01099887766',
        location: 'New Cairo, Katameya Heights',
        comingDate: today.subtract(const Duration(days: 7)),
        startDate: today.subtract(const Duration(days: 7)),
        endDate: today.subtract(const Duration(days: 5)),
        pickupTime: '10:00 AM',
        paymentMethod: 'Cash',
        status: ServiceRequestStatus.rejected,
        rejectionReason: 'Cart already reserved for those exact dates.',
        confirmationCode: 'RNT64019',
        pricePerDay: _cars[0].rentPricePerDay,
        createdAt: today.subtract(const Duration(days: 8)),
      ),
    ]);
  }

  bool _datesOverlap(
    DateTime startA,
    DateTime endA,
    DateTime startB,
    DateTime endB,
  ) {
    final sA = DateTime(startA.year, startA.month, startA.day);
    final eA = DateTime(endA.year, endA.month, endA.day);
    final sB = DateTime(startB.year, startB.month, startB.day);
    final eB = DateTime(endB.year, endB.month, endB.day);
    return !eA.isBefore(sB) && !eB.isBefore(sA);
  }

  @override
  Future<List<CompanyCarModel>> getAllFleetCars() async {
    return List<CompanyCarModel>.unmodifiable(_cars);
  }

  @override
  Future<List<CompanyCarModel>> getAvailableCars({
    int? seats,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    return _cars.where((car) {
      if (!car.isAvailable) return false;
      if (seats != null && car.seatsCount != seats) return false;
      if (startDate != null && endDate != null) {
        final hasConflict = _requests.any(
          (req) =>
              req.car.id == car.id &&
              (req.status == ServiceRequestStatus.approved ||
                  req.status == ServiceRequestStatus.inService) &&
              _datesOverlap(startDate, endDate, req.startDate, req.endDate),
        );
        if (hasConflict) return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<CompanyCarModel> addFleetCar(CompanyCarModel car) async {
    _cars.insert(0, car);
    return car;
  }

  @override
  Future<List<RentServiceModel>> getRentRequests({
    ServiceRequestStatus? status,
    String? searchQuery,
    String? customerId,
  }) async {
    final q = (searchQuery ?? '').trim().toLowerCase();
    return _requests.where((req) {
      if (status != null && req.status != status) return false;
      if (customerId != null &&
          customerId.isNotEmpty &&
          req.customerId != customerId) {
        return false;
      }
      if (q.isNotEmpty) {
        final match =
            req.id.toLowerCase().contains(q) ||
            req.customerName.toLowerCase().contains(q) ||
            req.car.id.toLowerCase().contains(q) ||
            req.car.displayName.toLowerCase().contains(q) ||
            req.location.toLowerCase().contains(q);
        if (!match) return false;
      }
      return true;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<RentServiceModel> createRentRequest({
    required CompanyCarModel car,
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String location,
    double? latitude,
    double? longitude,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupTime,
    String paymentMethod = 'Cash',
    String? notes,
    bool createdBySupport = false,
  }) async {
    final seq = _nextReqSeq++;
    final reqId = 'RNT-${DateTime.now().year}-${seq.toString().padLeft(3, '0')}';
    final code = 'RNT${10000 + Random().nextInt(89999)}';
    final request = RentServiceModel(
      id: reqId,
      car: car,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      location: location,
      latitude: latitude,
      longitude: longitude,
      comingDate: startDate,
      startDate: startDate,
      endDate: endDate,
      pickupTime: pickupTime,
      paymentMethod: paymentMethod,
      status:
          createdBySupport
              ? ServiceRequestStatus.approved
              : ServiceRequestStatus.pending,
      confirmationCode: code,
      pricePerDay: car.rentPricePerDay,
      notes: notes,
      createdBySupport: createdBySupport,
      createdAt: DateTime.now(),
    );
    _requests.insert(0, request);
    return request;
  }

  @override
  Future<RentServiceModel> updateRentStatus({
    required String requestId,
    required ServiceRequestStatus status,
    String? rejectionReason,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) {
      throw StateError('Rent request $requestId not found');
    }
    final updated = _requests[idx].copyWith(
      status: status,
      rejectionReason: rejectionReason,
    );
    _requests[idx] = updated;
    return updated;
  }

  @override
  Future<RentServiceModel> cancelRentRequest(String requestId) async {
    return updateRentStatus(
      requestId: requestId,
      status: ServiceRequestStatus.cancelled,
    );
  }

  @override
  Future<RentServiceModel> reportRentProblem({
    required String requestId,
    required String description,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) {
      throw StateError('Rent request $requestId not found');
    }
    final report = RentalProblemReport(
      id: 'PRB-${(_nextReportSeq++).toString().padLeft(3, '0')}',
      description: description,
      reportedAt: DateTime.now(),
    );
    final updatedReports = [..._requests[idx].problemReports, report];
    final updated = _requests[idx].copyWith(problemReports: updatedReports);
    _requests[idx] = updated;

    // Mirror issue on the company car's problem history for Admin Car Stats.
    final carIdx = _cars.indexWhere((c) => c.id == updated.car.id);
    if (carIdx != -1) {
      _cars[carIdx] = _cars[carIdx].copyWith(
        problems: [..._cars[carIdx].problems, '${report.id}: $description'],
      );
    }

    return updated;
  }

  @override
  Future<RentServiceModel> rateRentService({
    required String requestId,
    required double rating,
    String? comment,
  }) async {
    final idx = _requests.indexWhere((r) => r.id == requestId);
    if (idx == -1) {
      throw StateError('Rent request $requestId not found');
    }
    final updated = _requests[idx].copyWith(
      userRating: rating,
      userReviewComment: comment,
    );
    _requests[idx] = updated;

    // Update car rolling rating average.
    final carIdx = _cars.indexWhere((c) => c.id == updated.car.id);
    if (carIdx != -1) {
      final car = _cars[carIdx];
      final oldCount = car.reviewsCount;
      final oldAvg = car.carRate ?? rating;
      final newCount = oldCount + 1;
      final newAvg = ((oldAvg * oldCount) + rating) / newCount;
      _cars[carIdx] = car.copyWith(
        carRate: double.parse(newAvg.toStringAsFixed(1)),
        reviewsCount: newCount,
      );
    }

    return updated;
  }

  @override
  Future<RentAnalyticsSummary> getRentAnalytics() async {
    int pending = 0;
    int approved = 0;
    int inService = 0;
    int completed = 0;
    int rejected = 0;
    int cancelled = 0;
    int fourSeatActive = 0;
    int sixSeatActive = 0;
    int totalDaysSum = 0;
    double revenue = 0;
    final ratings = <double>[];

    for (final req in _requests) {
      totalDaysSum += req.totalDays;
      switch (req.status) {
        case ServiceRequestStatus.pending:
          pending++;
          break;
        case ServiceRequestStatus.approved:
          approved++;
          break;
        case ServiceRequestStatus.inService:
          inService++;
          break;
        case ServiceRequestStatus.completed:
          completed++;
          revenue += req.totalCost;
          break;
        case ServiceRequestStatus.rejected:
          rejected++;
          break;
        case ServiceRequestStatus.cancelled:
          cancelled++;
          break;
      }
      if (req.status == ServiceRequestStatus.approved ||
          req.status == ServiceRequestStatus.inService) {
        if (req.car.seatsCount == 4) {
          fourSeatActive++;
        } else {
          sixSeatActive++;
        }
      }
      if (req.userRating != null) {
        ratings.add(req.userRating!);
      }
    }

    final avgDays = _requests.isEmpty ? 0.0 : totalDaysSum / _requests.length;
    final avgRating =
        ratings.isEmpty
            ? 0.0
            : ratings.reduce((a, b) => a + b) / ratings.length;

    return RentAnalyticsSummary(
      totalBookings: _requests.length,
      pendingCount: pending,
      approvedCount: approved,
      inServiceCount: inService,
      completedCount: completed,
      rejectedCount: rejected,
      cancelledCount: cancelled,
      fourSeatActiveCount: fourSeatActive,
      sixSeatActiveCount: sixSeatActive,
      totalFleetCars: _cars.length,
      availableFleetCars: _cars.where((c) => c.isAvailable).length,
      averageRentalDays: double.parse(avgDays.toStringAsFixed(1)),
      totalRevenue: revenue,
      averageRating: double.parse(avgRating.toStringAsFixed(1)),
    );
  }
}
