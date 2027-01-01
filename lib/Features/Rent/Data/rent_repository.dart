import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';

/// Backend-agnostic contract for all User & Admin Rent operations.
///
/// Swap [MockRentRepository] for an HTTP/API implementation once backend
/// endpoints are provided — zero changes needed in screens or controllers.
abstract class RentRepository {
  Future<List<CompanyCarModel>> getAllFleetCars();

  Future<List<CompanyCarModel>> getAvailableCars({
    int? seats,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<CompanyCarModel> addFleetCar(CompanyCarModel car);

  Future<List<RentServiceModel>> getRentRequests({
    ServiceRequestStatus? status,
    String? searchQuery,
    String? customerId,
  });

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
  });

  Future<RentServiceModel> updateRentStatus({
    required String requestId,
    required ServiceRequestStatus status,
    String? rejectionReason,
  });

  Future<RentServiceModel> cancelRentRequest(String requestId);

  Future<RentServiceModel> reportRentProblem({
    required String requestId,
    required String description,
  });

  Future<RentServiceModel> rateRentService({
    required String requestId,
    required double rating,
    String? comment,
  });

  Future<RentAnalyticsSummary> getRentAnalytics();
}
