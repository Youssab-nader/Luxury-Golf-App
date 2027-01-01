import 'package:luxury_golf_app/Features/Rent/Data/rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/core/Config/api_config.dart';
import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Network/api_client.dart';
import 'package:luxury_golf_app/core/Network/api_endpoints.dart';

/// Real HTTP implementation of [RentRepository] mapped strictly to the
/// Luxury Golf Car OpenAPI 3.1.0 spec (Apidog).
///
/// Endpoints used:
/// - `GET /car` / `POST /car` (note: POST body is an array)
/// - `GET /rent` / `POST /rent` / `GET /rent/{rentId}` / `PUT /rent/{rentId}`
/// - `POST /feedback` (rating with `feedbackOn: "rents"`)
class RemoteRentRepository implements RentRepository {
  RemoteRentRepository({ApiClient? client})
    : _client = client ?? ApiClient();

  final ApiClient _client;

  final List<CompanyCarModel> _cachedCars = [];
  final Map<String, String> _localProblemHistory = {};

  /// Maps Flutter [ServiceRequestStatus] to exact OpenAPI `Rent.status` enum.
  static String toBackendStatus(ServiceRequestStatus status) {
    switch (status) {
      case ServiceRequestStatus.pending:
        return 'Under Review';
      case ServiceRequestStatus.approved:
        return 'Need Confirmation';
      case ServiceRequestStatus.inService:
        return 'Working right now';
      case ServiceRequestStatus.completed:
        return 'Finished';
      case ServiceRequestStatus.cancelled:
      case ServiceRequestStatus.rejected:
        // Note: backend Rent.status enum currently has no "Rejected" value.
        return 'Canceled';
    }
  }

  /// Maps backend OpenAPI `Rent.status` enum string back to [ServiceRequestStatus].
  static ServiceRequestStatus fromBackendStatus(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    switch (normalized) {
      case 'under review':
      case 'pending':
        return ServiceRequestStatus.pending;
      case 'need confirmation':
      case 'approved':
        return ServiceRequestStatus.approved;
      case 'working right now':
      case 'in progress':
      case 'in_service':
      case 'user has problem with the car he rented':
        return ServiceRequestStatus.inService;
      case 'finished':
      case 'completed':
        return ServiceRequestStatus.completed;
      case 'canceled':
      case 'cancelled':
        return ServiceRequestStatus.cancelled;
      case 'rejected':
        return ServiceRequestStatus.rejected;
      default:
        return ServiceRequestStatus.pending;
    }
  }

  /// Parses Unix seconds, Unix milliseconds, or ISO-8601 strings safely.
  static DateTime parseBackendDate(dynamic raw, {DateTime? fallback}) {
    if (raw == null) return fallback ?? DateTime.now();
    if (raw is DateTime) return raw;
    final text = raw.toString().trim();
    if (text.isEmpty) return fallback ?? DateTime.now();

    final asInt = int.tryParse(text);
    if (asInt != null) {
      // > 1e12 indicates milliseconds, otherwise Unix seconds.
      if (asInt > 1000000000000) {
        return DateTime.fromMillisecondsSinceEpoch(asInt);
      }
      return DateTime.fromMillisecondsSinceEpoch(asInt * 1000);
    }

    return DateTime.tryParse(text) ?? fallback ?? DateTime.now();
  }

  static String toUnixSeconds(DateTime date) =>
      (date.millisecondsSinceEpoch ~/ 1000).toString();

  /// Safely maps a backend Car JSON (handling both schema keys and example keys).
  static CompanyCarModel carFromBackendJson(Map<String, dynamic> json) {
    final mongoId = json['_id']?.toString() ?? json['id']?.toString();
    final vin = json['VIN']?.toString() ?? json['chassis_num']?.toString() ?? '';
    final brand = (json['brand'] ?? json['carBrand'] ?? '').toString();
    final model = (json['model'] ?? json['carModel'] ?? '').toString();
    final rawSeats = json['seats'] ?? json['num_of_seats'];
    final seats =
        (rawSeats == 6 || rawSeats == '6' || rawSeats == 's6')
            ? NumOfSeats.s6
            : NumOfSeats.f4;

    final purchaseDate = parseBackendDate(json['purchaseDate']);
    final imagesRaw = json['carImages'] ?? json['imagePath'];
    String? firstImageUrl;
    if (imagesRaw is List && imagesRaw.isNotEmpty) {
      firstImageUrl = ApiConfig.imageUrl(imagesRaw.first.toString());
    }

    return CompanyCarModel(
      id: (mongoId != null && mongoId.isNotEmpty) ? mongoId : vin,
      brandName: brand.isEmpty ? 'Golf' : brand,
      model: model.isEmpty ? 'Cart' : model,
      modelYear: purchaseDate.year.toString(),
      color: json['color']?.toString() ?? '',
      chassisNum: vin,
      numOfSeats: seats,
      // Future-proof: read pricing/specs if backend adds them later.
      rentPricePerDay:
          (json['rentPricePerDay'] ?? json['pricePerDay'] ?? 0 as num)
              .toDouble(),
      speedKmh: (json['speedKmh'] ?? json['speed'] ?? 40 as num).toDouble(),
      rangeKmPerCharge:
          (json['rangeKmPerCharge'] ?? json['range'] ?? 80 as num).toDouble(),
      carRate: (json['rating'] as num?)?.toDouble(),
      reviewsCount: (json['reviewsCount'] as num?)?.toInt() ?? 0,
      isAvailable: json['isAvailable'] as bool? ?? true,
      imageUrl: firstImageUrl,
      assetImagePath: 'assets/images/rent_service_card.png',
      imagesPaths: const [],
    );
  }

  /// Safely maps a backend Rent JSON (handles both unpopulated `carId` string
  /// from `GET /rent` and populated `carId` object from `GET /rent/{rentId}`).
  RentServiceModel _rentFromBackendJson(
    Map<String, dynamic> json,
    List<CompanyCarModel> knownCars,
  ) {
    final id = json['_id']?.toString() ?? json['id']?.toString() ?? '';
    final carField = json['carId'];

    CompanyCarModel car;
    if (carField is Map<String, dynamic>) {
      car = carFromBackendJson(carField);
    } else {
      final carIdStr = carField?.toString() ?? '';
      car = knownCars.firstWhere(
        (c) => c.id == carIdStr || c.chassisNum == carIdStr,
        orElse:
            () => CompanyCarModel(
              id: carIdStr.isEmpty ? 'CAR' : carIdStr,
              brandName: 'Golf',
              model: 'Cart',
              modelYear: '',
              color: '',
              chassisNum: carIdStr,
              numOfSeats: NumOfSeats.f4,
              rentPricePerDay: 0,
              isAvailable: true,
              assetImagePath: 'assets/images/rent_service_card.png',
              imagesPaths: const [],
            ),
      );
    }

    // OpenAPI spec: location is [longitude, latitude]
    double? lng;
    double? lat;
    String locationText = 'Selected map location';
    final locRaw = json['location'];
    if (locRaw is List && locRaw.length >= 2) {
      lng = double.tryParse(locRaw[0].toString());
      lat = double.tryParse(locRaw[1].toString());
      if (lat != null && lng != null) {
        locationText = '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
      }
    } else if (locRaw is List && locRaw.length == 1) {
      // Handle example quirk: ["-45.4147, -52.717"]
      final parts = locRaw.first.toString().split(',');
      if (parts.length == 2) {
        lng = double.tryParse(parts[0].trim());
        lat = double.tryParse(parts[1].trim());
        if (lat != null && lng != null) {
          locationText = '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}';
        }
      }
    }

    final startDate = parseBackendDate(json['startDate']);
    final endDate = parseBackendDate(
      json['endDate'],
      fallback: startDate.add(const Duration(days: 1)),
    );
    final createdAt = parseBackendDate(json['createdAt'], fallback: startDate);
    final problemDesc = (json['problemDescription'] ?? '').toString().trim();

    final problemReports = <RentalProblemReport>[];
    if (problemDesc.isNotEmpty) {
      problemReports.add(
        RentalProblemReport(
          id: 'PRB-$id',
          description: problemDesc,
          reportedAt: parseBackendDate(json['updateAt'], fallback: createdAt),
        ),
      );
    } else if (_localProblemHistory.containsKey(id)) {
      problemReports.add(
        RentalProblemReport(
          id: 'PRB-$id',
          description: _localProblemHistory[id]!,
          reportedAt: DateTime.now(),
        ),
      );
    }

    final shortCodeSource = id.length >= 6 ? id.substring(id.length - 6) : id;

    return RentServiceModel(
      id: id,
      car: car,
      customerId: json['userId']?.toString() ?? '',
      customerName:
          json['userName']?.toString() ??
          json['customerName']?.toString() ??
          'Customer ${json['userId']?.toString() ?? ''}'.trim(),
      customerPhone: json['userPhone']?.toString() ?? '',
      location: locationText,
      latitude: lat,
      longitude: lng,
      comingDate: startDate,
      startDate: startDate,
      endDate: endDate,
      pickupTime:
          '${startDate.hour.toString().padLeft(2, '0')}:${startDate.minute.toString().padLeft(2, '0')}',
      paymentMethod: 'Cash',
      status: fromBackendStatus(json['status']?.toString()),
      confirmationCode: 'RNT${shortCodeSource.toUpperCase()}',
      pricePerDay: car.rentPricePerDay,
      problemReports: problemReports,
      createdAt: createdAt,
    );
  }

  List<Map<String, dynamic>> _extractList(dynamic response) {
    if (response is List) {
      return response.whereType<Map<String, dynamic>>().toList();
    }
    if (response is Map<String, dynamic>) {
      for (final key in ['data', 'cars', 'rents', 'items', 'results']) {
        final nested = response[key];
        if (nested is List) {
          return nested.whereType<Map<String, dynamic>>().toList();
        }
      }
    }
    return const [];
  }

  @override
  Future<List<CompanyCarModel>> getAllFleetCars() async {
    final res = await _client.get(
      ApiEndpoints.cars,
      queryParameters: {'page': 1},
    );
    final cars = _extractList(res).map(carFromBackendJson).toList();
    _cachedCars
      ..clear()
      ..addAll(cars);
    return cars;
  }

  @override
  Future<List<CompanyCarModel>> getAvailableCars({
    int? seats,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final res = await _client.get(
      ApiEndpoints.cars,
      queryParameters: {
        'page': 1,
        if (seats != null) 'seats': seats.toString(),
        if (startDate != null) 'startDate': startDate.toIso8601String(),
        if (endDate != null) 'endDate': endDate.toIso8601String(),
      },
    );
    final cars = _extractList(res).map(carFromBackendJson).toList();
    if (_cachedCars.isEmpty) {
      _cachedCars.addAll(cars);
    }
    return cars;
  }

  @override
  Future<CompanyCarModel> addFleetCar(CompanyCarModel car) async {
    final parsedYear = int.tryParse(car.modelYear) ?? DateTime.now().year;
    final purchaseDate = DateTime(parsedYear, 1, 1);

    // OpenAPI spec: POST /car expects an ARRAY of car objects.
    await _client.post(
      ApiEndpoints.cars,
      body: [
        {
          'VIN': car.chassisNum,
          'brand': car.brandName,
          'model': car.model,
          'seats': car.seatsCount,
          'purchaseDate': toUnixSeconds(purchaseDate),
          'carImages': car.imageUrl != null ? [car.imageUrl] : <String>[],
          'color': car.color,
        },
      ],
    );

    await getAllFleetCars();
    return car;
  }

  @override
  Future<List<RentServiceModel>> getRentRequests({
    ServiceRequestStatus? status,
    String? searchQuery,
    String? customerId,
  }) async {
    if (_cachedCars.isEmpty) {
      try {
        await getAllFleetCars();
      } catch (_) {}
    }

    // OpenAPI spec marks `startDate` and `page` as required on GET /rent.
    final defaultStart = DateTime(2020, 1, 1);
    final res = await _client.get(
      ApiEndpoints.rents,
      queryParameters: {
        'page': '1',
        'startDate': toUnixSeconds(defaultStart),
      },
    );

    final items =
        _extractList(res)
            .map((json) => _rentFromBackendJson(json, _cachedCars))
            .where((req) {
              if (status != null && req.status != status) return false;
              if (customerId != null &&
                  customerId.isNotEmpty &&
                  req.customerId != customerId) {
                return false;
              }
              final q = (searchQuery ?? '').trim().toLowerCase();
              if (q.isNotEmpty) {
                final match =
                    req.id.toLowerCase().contains(q) ||
                    req.customerName.toLowerCase().contains(q) ||
                    req.car.id.toLowerCase().contains(q) ||
                    req.car.displayName.toLowerCase().contains(q);
                if (!match) return false;
              }
              return true;
            })
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return items;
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
    final lng = longitude ?? 31.2357;
    final lat = latitude ?? 30.0444;

    // OpenAPI spec:
    // - location must be [longitude, latitude]
    // - problemDescription is marked required even on creation
    final res = await _client.post(
      ApiEndpoints.rents,
      body: {
        'carId': car.id,
        'startDate': toUnixSeconds(startDate),
        'endDate': toUnixSeconds(endDate),
        'location': [lng, lat],
        'status':
            createdBySupport
                ? toBackendStatus(ServiceRequestStatus.approved)
                : toBackendStatus(ServiceRequestStatus.pending),
        'problemDescription': notes ?? '',
      },
    );

    if (res is Map<String, dynamic>) {
      return _rentFromBackendJson(res, [..._cachedCars, car]).copyWith(
        customerName: customerName,
        customerPhone: customerPhone,
        location: location,
        pickupTime: pickupTime,
        notes: notes,
        createdBySupport: createdBySupport,
      );
    }

    throw const ApiException(
      statusCode: 500,
      message: 'Unexpected response format from POST /rent',
    );
  }

  @override
  Future<RentServiceModel> updateRentStatus({
    required String requestId,
    required ServiceRequestStatus status,
    String? rejectionReason,
  }) async {
    await _client.put(
      ApiEndpoints.rentById(requestId),
      body: {'status': toBackendStatus(status)},
    );

    final detailRes = await _client.get(ApiEndpoints.rentById(requestId));
    if (detailRes is Map<String, dynamic>) {
      return _rentFromBackendJson(detailRes, _cachedCars).copyWith(
        status: status,
        rejectionReason: rejectionReason,
      );
    }
    throw ApiException(
      statusCode: 500,
      message: 'Failed to reload updated rent $requestId',
    );
  }

  @override
  Future<RentServiceModel> cancelRentRequest(String requestId) {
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
    _localProblemHistory[requestId] = description;
    await _client.put(
      ApiEndpoints.rentById(requestId),
      body: {
        'status': 'User has problem with the car he rented',
        'problemDescription': description,
      },
    );

    final detailRes = await _client.get(ApiEndpoints.rentById(requestId));
    if (detailRes is Map<String, dynamic>) {
      return _rentFromBackendJson(detailRes, _cachedCars);
    }
    throw ApiException(
      statusCode: 500,
      message: 'Failed to reload rent $requestId after report',
    );
  }

  @override
  Future<RentServiceModel> rateRentService({
    required String requestId,
    required double rating,
    String? comment,
  }) async {
    // OpenAPI spec: POST /feedback uses feedbackOn: "rents", stars, description
    await _client.post(
      ApiEndpoints.feedbacks,
      body: {
        'feedbackOn': 'rents',
        'referenceId': requestId,
        'stars': rating,
        'description': comment ?? '',
      },
    );

    final detailRes = await _client.get(ApiEndpoints.rentById(requestId));
    if (detailRes is Map<String, dynamic>) {
      return _rentFromBackendJson(detailRes, _cachedCars).copyWith(
        userRating: rating,
        userReviewComment: comment,
      );
    }
    throw ApiException(
      statusCode: 500,
      message: 'Failed to reload rent $requestId after rating',
    );
  }

  @override
  Future<RentAnalyticsSummary> getRentAnalytics() async {
    final cars = await getAllFleetCars();
    final requests = await getRentRequests();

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

    for (final req in requests) {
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

    final avgDays = requests.isEmpty ? 0.0 : totalDaysSum / requests.length;
    final avgRating =
        ratings.isEmpty
            ? 0.0
            : ratings.reduce((a, b) => a + b) / ratings.length;

    return RentAnalyticsSummary(
      totalBookings: requests.length,
      pendingCount: pending,
      approvedCount: approved,
      inServiceCount: inService,
      completedCount: completed,
      rejectedCount: rejected,
      cancelledCount: cancelled,
      fourSeatActiveCount: fourSeatActive,
      sixSeatActiveCount: sixSeatActive,
      totalFleetCars: cars.length,
      availableFleetCars: cars.where((c) => c.isAvailable).length,
      averageRentalDays: double.parse(avgDays.toStringAsFixed(1)),
      totalRevenue: revenue,
      averageRating: double.parse(avgRating.toStringAsFixed(1)),
    );
  }
}
