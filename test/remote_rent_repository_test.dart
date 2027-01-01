import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/remote_notification_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Data/remote_rent_repository.dart';
import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Network/api_client.dart';

void main() {
  group('OpenAPI 3.1.0 Docker backend integration', () {
    test('RemoteRentRepository sends exact JWT, [lng, lat], array body, and parses responses', () async {
      final captured = <String, dynamic>{};

      final mockHttp = MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer test-jwt-123');

        if (request.method == 'GET' && request.url.path == '/api/v1/car') {
          expect(request.url.queryParameters['page'], '1');
          return http.Response(
            jsonEncode([
              {
                '_id': 'mongo-car-1',
                'VIN': '12345678901234567',
                'brand': 'Club Car',
                'model': 'Onward 4',
                'seats': 4,
                'purchaseDate': '1735689600',
                'carImages': ['img-uuid-1'],
                'color': '#FFFFFF',
              },
              {
                '_id': 'mongo-car-2',
                'VIN': '76543210987654321',
                'carBrand': 'EZ-GO',
                'carModel': 'RXV 6',
                'seats': 6,
                'purchaseDate': '2025-02-01T00:00:00Z',
                'imagePath': ['img-uuid-2'],
                'color': '#000000',
              },
            ]),
            200,
          );
        }

        if (request.method == 'POST' && request.url.path == '/api/v1/car') {
          final decoded = jsonDecode(request.body);
          expect(decoded, isA<List>());
          captured['postCar'] = decoded;
          return http.Response('{}', 200);
        }

        if (request.method == 'POST' && request.url.path == '/api/v1/rent') {
          final decoded = jsonDecode(request.body) as Map<String, dynamic>;
          captured['postRent'] = decoded;
          return http.Response(
            jsonEncode({
              '_id': 'mongo-rent-99',
              'userId': 'user-1',
              'carId': decoded['carId'],
              'startDate': decoded['startDate'],
              'endDate': decoded['endDate'],
              'location': decoded['location'],
              'status': 'Under Review',
              'problemDescription': decoded['problemDescription'],
              'createdAt': '1787575856',
            }),
            200,
          );
        }

        if (request.method == 'PUT' &&
            request.url.path == '/api/v1/rent/mongo-rent-99') {
          captured['putRent'] = jsonDecode(request.body);
          return http.Response('{}', 200);
        }

        if (request.method == 'GET' &&
            request.url.path == '/api/v1/rent/mongo-rent-99') {
          return http.Response(
            jsonEncode({
              '_id': 'mongo-rent-99',
              'userId': 'user-1',
              'carId': {
                '_id': 'mongo-car-1',
                'VIN': '12345678901234567',
                'brand': 'Club Car',
                'model': 'Onward 4',
                'seats': 4,
                'purchaseDate': '1735689600',
                'carImages': ['img-uuid-1'],
                'color': '#FFFFFF',
              },
              'startDate': '1787575856',
              'endDate': '1787835056',
              'location': [31.2357, 30.0444],
              'status': 'User has problem with the car he rented',
              'problemDescription': 'Battery dropping fast',
            }),
            200,
          );
        }

        if (request.method == 'POST' &&
            request.url.path == '/api/v1/feedback') {
          captured['postFeedback'] = jsonDecode(request.body);
          return http.Response(
            jsonEncode({'_id': 'fb-1', 'stars': 5, 'feedbackOn': 'rents'}),
            200,
          );
        }

        return http.Response('{"message":"Not Found"}', 404);
      });

      final apiClient = ApiClient(
        client: mockHttp,
        baseUrl: 'http://localhost:3000/api/v1',
        tokenProvider: () => 'test-jwt-123',
        onTokenReceived: (_) async {},
      );
      final repo = RemoteRentRepository(client: apiClient);

      // GET /car supports both schema keys and example keys
      final cars = await repo.getAllFleetCars();
      expect(cars.length, 2);
      expect(cars[0].displayName, 'Club Car Onward 4');
      expect(cars[1].displayName, 'EZ-GO RXV 6');
      expect(cars[1].seatsCount, 6);

      // POST /car sends an ARRAY
      await repo.addFleetCar(
        CompanyCarModel(
          brandName: 'Yamaha',
          model: 'Drive2',
          modelYear: '2025',
          color: '#112233',
          chassisNum: 'YM123456789012345',
          numOfSeats: NumOfSeats.f4,
          rentPricePerDay: 1400,
          isAvailable: true,
          imagesPaths: const [],
        ),
      );
      final postCarBody = captured['postCar'] as List;
      expect(postCarBody.length, 1);
      expect(postCarBody.first['VIN'], 'YM123456789012345');

      // POST /rent sends [longitude, latitude] and required problemDescription
      final created = await repo.createRentRequest(
        car: cars.first,
        customerId: 'user-1',
        customerName: 'Test Customer',
        customerPhone: '01012345678',
        location: 'Cairo',
        latitude: 30.0444,
        longitude: 31.2357,
        startDate: DateTime.fromMillisecondsSinceEpoch(1787575856 * 1000),
        endDate: DateTime.fromMillisecondsSinceEpoch(1787835056 * 1000),
        pickupTime: '10:00 AM',
      );
      expect(created.id, 'mongo-rent-99');
      expect(created.status, ServiceRequestStatus.pending);
      expect(captured['postRent']['location'], [31.2357, 30.0444]);
      expect(captured['postRent']['problemDescription'], '');

      // PUT /rent/{id} problem report
      final reported = await repo.reportRentProblem(
        requestId: 'mongo-rent-99',
        description: 'Battery dropping fast',
      );
      expect(
        captured['putRent']['status'],
        'User has problem with the car he rented',
      );
      expect(reported.problemReports.first.description, 'Battery dropping fast');

      // POST /feedback for rating
      final rated = await repo.rateRentService(
        requestId: 'mongo-rent-99',
        rating: 5,
        comment: 'Awesome cart!',
      );
      expect(captured['postFeedback']['feedbackOn'], 'rents');
      expect(captured['postFeedback']['stars'], 5);
      expect(rated.userRating, 5);
    });

    test('RemoteNotificationRepository registers device token via POST /userDevices', () async {
      Map<String, dynamic>? sentBody;
      final mockHttp = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/api/v1/userDevices');
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(jsonEncode({'_id': 'dev-1'}), 200);
      });

      final apiClient = ApiClient(
        client: mockHttp,
        baseUrl: 'http://localhost:3000/api/v1',
        tokenProvider: () => 'jwt',
        onTokenReceived: (_) async {},
      );
      final repo = RemoteNotificationRepository(
        client: apiClient,
        roleProvider: () => 'Users',
      );

      await repo.registerDeviceToken(token: 'fcm-abc', platform: 'android');
      expect(sentBody?['modelName'], 'Users');
      final devices = sentBody?['devices'] as List;
      expect(devices.first['platform'], 'Android');
      expect(devices.first['token'], 'fcm-abc');
      expect(devices.first['allowNotification'], true);
    });
  });
}
