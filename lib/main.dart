import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_golf_app/Features/Auth/Controllers/auth_controller.dart';
import 'package:luxury_golf_app/Features/Auth/Data/mock_auth_repository.dart';
import 'package:luxury_golf_app/Features/Auth/Data/remote_auth_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/mock_notification_repository.dart';
import 'package:luxury_golf_app/Features/Notifications/Data/remote_notification_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Data/mock_rent_repository.dart';
import 'package:luxury_golf_app/Features/Rent/Data/remote_rent_repository.dart';
import 'package:luxury_golf_app/core/Config/api_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';
import 'package:luxury_golf_app/core/routing/router_generation.dart';
import 'package:luxury_golf_app/core/styles/app_themes.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PreferencesManager().init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final AuthController _authController;
  late final NotificationController _notificationController;
  late final RentController _rentController;

  @override
  void initState() {
    super.initState();
    final authRepo =
        ApiConfig.useMockApi
            ? MockAuthRepository.instance
            : RemoteAuthRepository();
    final notificationRepo =
        ApiConfig.useMockApi
            ? MockNotificationRepository.instance
            : RemoteNotificationRepository();
    final rentRepo =
        ApiConfig.useMockApi
            ? MockRentRepository.instance
            : RemoteRentRepository();

    _authController = AuthController(repository: authRepo);
    _notificationController = NotificationController(
      repository: notificationRepo,
    );
    _rentController = RentController(
      repository: rentRepo,
      notifications: _notificationController,
    );
  }

  @override
  void dispose() {
    _rentController.dispose();
    _notificationController.dispose();
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authController),
        ChangeNotifierProvider.value(value: _notificationController),
        ChangeNotifierProvider.value(value: _rentController),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            title: 'Luxury Golf Egypt ',
            theme: AppThemes.lightTheme,
            routerConfig: RouterGeneration.mainRoutingInApp,
          );
        },
      ),
    );
  }
}
