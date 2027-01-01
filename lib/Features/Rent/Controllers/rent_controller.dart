import 'package:flutter/foundation.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Data/mock_rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Data/rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

/// Shared state controller for both User and Admin Rent flows.
///
/// Backed by [RentRepository] so replacing [MockRentRepository] with an API
/// client requires changing only the default constructor dependency.
class RentController extends ChangeNotifier {
  RentController({
    RentRepository? repository,
    NotificationController? notifications,
  }) : _repository = repository ?? MockRentRepository.instance,
       _notifications = notifications {
    refreshAll();
  }

  final RentRepository _repository;
  final NotificationController? _notifications;

  bool isLoading = false;
  String? errorMessage;

  // Draft booking state (User Rent flow)
  DateTime? startDate;
  DateTime? endDate;
  String pickupTime = '9:00 AM';
  int? selectedSeatsFilter; // null = All, 4 or 6
  CompanyCarModel? selectedCar;
  String? selectedLocation;
  double? selectedLat;
  double? selectedLng;
  RentServiceModel? lastCreatedRequest;

  // Loaded data
  List<CompanyCarModel> allFleetCars = [];
  List<CompanyCarModel> availableCars = [];
  List<RentServiceModel> allRequests = [];
  RentAnalyticsSummary? analytics;

  static const List<String> availablePickupTimes = [
    '8:00 AM',
    '9:00 AM',
    '10:00 AM',
    '11:00 AM',
    '12:00 PM',
    '1:00 PM',
    '2:00 PM',
    '3:00 PM',
    '4:00 PM',
    '5:00 PM',
    '6:00 PM',
  ];

  int get totalDays {
    if (startDate == null || endDate == null) return 0;
    final start = DateTime(startDate!.year, startDate!.month, startDate!.day);
    final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
    final diff = end.difference(start).inDays;
    return diff < 1 ? 1 : diff;
  }

  double get estimatedTotalCost {
    if (selectedCar == null || totalDays == 0) return 0;
    return selectedCar!.rentPricePerDay * totalDays;
  }

  List<RentServiceModel> get activeUserRequests =>
      allRequests.where((r) => r.status.isActive).toList();

  List<RentServiceModel> get historyUserRequests =>
      allRequests.where((r) => r.status.isHistory).toList();

  List<RentServiceModel> rentalsForCar(String carId) =>
      allRequests.where((r) => r.car.id == carId).toList();

  List<RentServiceModel> filterRequests({
    ServiceRequestStatus? status,
    String searchQuery = '',
  }) {
    final q = searchQuery.trim().toLowerCase();
    return allRequests.where((req) {
      if (status != null && req.status != status) return false;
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
    }).toList();
  }

  Future<void> refreshAll() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _repository.getAllFleetCars(),
        _repository.getAvailableCars(
          seats: selectedSeatsFilter,
          startDate: startDate,
          endDate: endDate,
        ),
        _repository.getRentRequests(),
        _repository.getRentAnalytics(),
      ]);
      allFleetCars = results[0] as List<CompanyCarModel>;
      availableCars = results[1] as List<CompanyCarModel>;
      allRequests = results[2] as List<RentServiceModel>;
      analytics = results[3] as RentAnalyticsSummary;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setRentalPeriod({
    DateTime? start,
    DateTime? end,
    String? time,
  }) async {
    if (start != null) {
      startDate = start;
      if (endDate != null && !endDate!.isAfter(start)) {
        endDate = null;
      }
    }
    if (end != null) endDate = end;
    if (time != null) pickupTime = time;
    await loadAvailableCars();
  }

  Future<void> setSeatsFilter(int? seats) async {
    selectedSeatsFilter = seats;
    await loadAvailableCars();
  }

  Future<void> loadAvailableCars() async {
    availableCars = await _repository.getAvailableCars(
      seats: selectedSeatsFilter,
      startDate: startDate,
      endDate: endDate,
    );
    notifyListeners();
  }

  void selectCar(CompanyCarModel car) {
    selectedCar = car;
    notifyListeners();
  }

  void setPickupLocation({required String address, double? lat, double? lng}) {
    selectedLocation = address;
    selectedLat = lat;
    selectedLng = lng;
    notifyListeners();
  }

  Future<RentServiceModel> submitBooking({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String location,
    double? latitude,
    double? longitude,
    String? notes,
    bool createdBySupport = false,
  }) async {
    final car = selectedCar;
    final start = startDate;
    final end = endDate;
    if (car == null || start == null || end == null) {
      throw StateError('Please select rental dates and a cart first.');
    }

    final created = await _repository.createRentRequest(
      car: car,
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      location: location,
      latitude: latitude ?? selectedLat,
      longitude: longitude ?? selectedLng,
      startDate: start,
      endDate: end,
      pickupTime: pickupTime,
      paymentMethod: 'Cash',
      notes: notes,
      createdBySupport: createdBySupport,
    );
    lastCreatedRequest = created;
    await _notifications?.notifyRentCreated(created);
    await refreshAll();
    return created;
  }

  Future<RentServiceModel> submitSupportBooking({
    required CompanyCarModel car,
    required String customerName,
    required String customerPhone,
    required String location,
    double? latitude,
    double? longitude,
    required DateTime startDate,
    required DateTime endDate,
    required String pickupTime,
    String? notes,
  }) async {
    final created = await _repository.createRentRequest(
      car: car,
      customerId: 'CUST-SUP-${DateTime.now().millisecondsSinceEpoch % 10000}',
      customerName: customerName,
      customerPhone: customerPhone,
      location: location,
      latitude: latitude,
      longitude: longitude,
      startDate: startDate,
      endDate: endDate,
      pickupTime: pickupTime,
      paymentMethod: 'Cash',
      notes: notes,
      createdBySupport: true,
    );
    await _notifications?.notifyRentCreated(created);
    await refreshAll();
    return created;
  }

  void resetDraft() {
    startDate = null;
    endDate = null;
    pickupTime = '9:00 AM';
    selectedSeatsFilter = null;
    selectedCar = null;
    selectedLocation = null;
    selectedLat = null;
    selectedLng = null;
    notifyListeners();
  }

  Future<void> addFleetCar(CompanyCarModel car) async {
    await _repository.addFleetCar(car);
    await refreshAll();
  }

  Future<void> updateStatus({
    required String requestId,
    required ServiceRequestStatus status,
    String? rejectionReason,
  }) async {
    final updated = await _repository.updateRentStatus(
      requestId: requestId,
      status: status,
      rejectionReason: rejectionReason,
    );
    await _notifications?.notifyRentStatusChanged(updated);
    await refreshAll();
  }

  Future<void> cancelRequest(String requestId) async {
    final updated = await _repository.cancelRentRequest(requestId);
    await _notifications?.notifyRentStatusChanged(updated);
    await refreshAll();
  }

  Future<void> reportProblem({
    required String requestId,
    required String description,
  }) async {
    final updated = await _repository.reportRentProblem(
      requestId: requestId,
      description: description,
    );
    await _notifications?.notifyRentProblemReported(
      req: updated,
      description: description,
    );
    await refreshAll();
  }

  Future<void> rateService({
    required String requestId,
    required double rating,
    String? comment,
  }) async {
    final updated = await _repository.rateRentService(
      requestId: requestId,
      rating: rating,
      comment: comment,
    );
    await _notifications?.notifyRentRated(
      req: updated,
      rating: rating,
      comment: comment,
    );
    await refreshAll();
  }
}
