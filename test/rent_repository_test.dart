import 'package:flutter_test/flutter_test.dart';
import 'package:luxury_golf_app/Features/Rent/Data/mock_rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

void main() {
  group('Rent feature models & repository lifecycle', () {
    test('CompanyCarModel.genCarID never throws on short strings', () {
      final car = CompanyCarModel(
        brandName: 'A',
        model: 'B',
        modelYear: '2025',
        color: 'W',
        chassisNum: '1',
        numOfSeats: NumOfSeats.f4,
        rentPricePerDay: 1000,
        isAvailable: true,
        imagesPaths: const [],
      );
      expect(car.id.isNotEmpty, true);
      expect(car.seatsCount, 4);
    });

    test('CompanyCarModel & RentServiceModel JSON round-trip', () {
      final car = CompanyCarModel(
        id: 'CC-TEST-01',
        brandName: 'Club Car',
        model: 'Onward',
        modelYear: '2025',
        color: 'White',
        chassisNum: '12345678901234567',
        numOfSeats: NumOfSeats.s6,
        rentPricePerDay: 2000,
        speedKmh: 42,
        rangeKmPerCharge: 95,
        carRate: 4.9,
        reviewsCount: 10,
        isAvailable: true,
        imagesPaths: const [],
      );
      final restoredCar = CompanyCarModel.fromJson(car.toJson());
      expect(restoredCar.id, 'CC-TEST-01');
      expect(restoredCar.seatsCount, 6);
      expect(restoredCar.speedKmh, 42);
      expect(restoredCar.rangeKmPerCharge, 95);

      final now = DateTime(2026, 6, 1);
      final req = RentServiceModel(
        id: 'RNT-2026-999',
        car: car,
        customerId: 'CUST-1',
        customerName: 'Test User',
        customerPhone: '01012345678',
        location: 'El Gouna',
        comingDate: now,
        startDate: now,
        endDate: now.add(const Duration(days: 3)),
        pickupTime: '10:00 AM',
        confirmationCode: 'RNT99999',
        pricePerDay: 2000,
        status: ServiceRequestStatus.inService,
        createdAt: now,
      );
      expect(req.totalDays, 3);
      expect(req.totalCost, 6000);

      final restoredReq = RentServiceModel.fromJson(req.toJson());
      expect(restoredReq.id, 'RNT-2026-999');
      expect(restoredReq.status, ServiceRequestStatus.inService);
      expect(restoredReq.totalDays, 3);
    });

    test('End-to-end Rent lifecycle in MockRentRepository', () async {
      final repo = MockRentRepository.instance;
      final cars = await repo.getAllFleetCars();
      expect(cars, isNotEmpty);

      final car = cars.firstWhere((c) => c.isAvailable);
      final start = DateTime.now().add(const Duration(days: 40));
      final end = start.add(const Duration(days: 4));

      // 1. User creates pending request
      final created = await repo.createRentRequest(
        car: car,
        customerId: 'CUST-TEST',
        customerName: 'Lifecycle Tester',
        customerPhone: '01011112222',
        location: 'Marassi',
        startDate: start,
        endDate: end,
        pickupTime: '10:00 AM',
      );
      expect(created.status, ServiceRequestStatus.pending);
      expect(created.canCancel, true);
      expect(created.totalDays, 4);

      // 2. Admin approves -> car unavailable for overlapping dates
      final approved = await repo.updateRentStatus(
        requestId: created.id,
        status: ServiceRequestStatus.approved,
      );
      expect(approved.status, ServiceRequestStatus.approved);
      final overlapping = await repo.getAvailableCars(
        startDate: start.add(const Duration(days: 1)),
        endDate: end,
      );
      expect(overlapping.any((c) => c.id == car.id), false);

      // 3. Admin starts service -> user reports problem
      final inService = await repo.updateRentStatus(
        requestId: created.id,
        status: ServiceRequestStatus.inService,
      );
      expect(inService.canReportProblem, true);
      final reported = await repo.reportRentProblem(
        requestId: created.id,
        description: 'Rear light flickering',
      );
      expect(reported.problemReports.length, 1);

      // 4. Admin completes -> user rates
      final completed = await repo.updateRentStatus(
        requestId: created.id,
        status: ServiceRequestStatus.completed,
      );
      expect(completed.canRate, true);
      final rated = await repo.rateRentService(
        requestId: created.id,
        rating: 5.0,
        comment: 'Great service',
      );
      expect(rated.userRating, 5.0);

      // 5. Analytics reflects updated data
      final analytics = await repo.getRentAnalytics();
      expect(analytics.totalBookings, greaterThanOrEqualTo(1));
      expect(analytics.completedCount, greaterThanOrEqualTo(1));
    });
  });
}
