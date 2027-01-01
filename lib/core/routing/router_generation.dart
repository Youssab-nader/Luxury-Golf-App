import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Admins/Features/add_cars/add_new_car_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/add_emp/admins_Sign_up.dart';
import 'package:luxury_golf_app/Features/Admins/Features/add_emp/see_accounts_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/main/admin_home_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/notifications/admin_notifications_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/rent/admin_create_rent_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/rent/admin_rent_analysis_screen.dart';
import 'package:luxury_golf_app/Features/Admins/Features/rent/admin_rent_requests_screen.dart';
import 'package:luxury_golf_app/Features/Auth/Sign_in/login_screen.dart';
import 'package:luxury_golf_app/Features/Auth/Sign_up/sign_up_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Controllers/fix_service_controller.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/checkout_customerinfo_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/checkout_repair_details_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/fix_history_service_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/fix_home_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/fix_pinding_service_screen.dart';
import 'package:luxury_golf_app/Features/Fixing/Screens/servise_confirm_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/available_carts_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/pending_rent_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/recent_rent_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/rent_booking_confirmed_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/rent_checkout_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/rent_home_screen.dart';
import 'package:luxury_golf_app/Features/Rent/Screens/renting_date_screen.dart';
import 'package:luxury_golf_app/Features/main/get_started_screen.dart';
import 'package:luxury_golf_app/Features/main/navigation_bar_widget.dart';
import 'package:luxury_golf_app/Features/main/splash_screen.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:provider/provider.dart';

class RouterGeneration {
  static GoRouter mainRoutingInApp = GoRouter(
    errorBuilder:
        (context, state) =>
            const Scaffold(body: Center(child: Text('Invalid Screen'))),
    initialLocation: AppRouts.splash,
    routes: [
      GoRoute(
        name: AppRouts.splash,
        path: AppRouts.splash,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRouts.getSrarted,
        path: AppRouts.getSrarted,
        builder: (context, state) => const GetStartedScreen(),
      ),
      GoRoute(
        name: AppRouts.signUp,
        path: AppRouts.signUp,
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        name: AppRouts.login,
        path: AppRouts.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        name: AppRouts.main,
        path: AppRouts.main,
        builder: (context, state) => const MainScreens(),
      ),

      // Admin routes
      GoRoute(
        name: AppRouts.adminsHome,
        path: AppRouts.adminsHome,
        builder: (context, state) => const AdminsHomeScreen(),
      ),
      GoRoute(
        name: AppRouts.addNewEmp,
        path: AppRouts.addNewEmp,
        builder: (context, state) => const AddNewEmpScreen(),
      ),
      GoRoute(
        name: AppRouts.addNewCar,
        path: AppRouts.addNewCar,
        builder: (context, state) => const AddNewCarScreen(),
      ),
      GoRoute(
        name: AppRouts.seeEmpAccounts,
        path: AppRouts.seeEmpAccounts,
        builder: (context, state) => const SeeAccountsScreen(),
      ),
      GoRoute(
        name: AppRouts.adminRentRequests,
        path: AppRouts.adminRentRequests,
        builder: (context, state) => const AdminRentRequestsScreen(),
      ),
      GoRoute(
        name: AppRouts.adminRentAnalysis,
        path: AppRouts.adminRentAnalysis,
        builder: (context, state) => const AdminRentAnalysisScreen(),
      ),
      GoRoute(
        name: AppRouts.adminCreateRent,
        path: AppRouts.adminCreateRent,
        builder: (context, state) => const AdminCreateRentScreen(),
      ),
      GoRoute(
        name: AppRouts.adminNotifications,
        path: AppRouts.adminNotifications,
        builder: (context, state) => const AdminNotificationsScreen(),
      ),

      // User Rent routes
      GoRoute(
        name: AppRouts.rent,
        path: AppRouts.rent,
        builder: (context, state) => const RentScreen(),
      ),
      GoRoute(
        name: AppRouts.rentingDateScreen,
        path: AppRouts.rentingDateScreen,
        builder: (context, state) => const DateOfRentingScreen(),
      ),
      GoRoute(
        name: AppRouts.rentAvailableCarts,
        path: AppRouts.rentAvailableCarts,
        builder: (context, state) => const AvailableCartsScreen(),
      ),
      GoRoute(
        name: AppRouts.rentCheckout,
        path: AppRouts.rentCheckout,
        builder: (context, state) => const RentCheckoutScreen(),
      ),
      GoRoute(
        name: AppRouts.rentBookingConfirmed,
        path: AppRouts.rentBookingConfirmed,
        builder: (context, state) => const RentBookingConfirmedScreen(),
      ),
      GoRoute(
        name: AppRouts.rentPendingServices,
        path: AppRouts.rentPendingServices,
        builder: (context, state) => const PendingRentScreen(),
      ),
      GoRoute(
        name: AppRouts.rentHistory,
        path: AppRouts.rentHistory,
        builder: (context, state) => const RecentRentScreen(),
      ),

      // Fix routes
      ShellRoute(
        builder: (context, state, child) {
          return ChangeNotifierProvider(
            create: (_) => FixServiceController(),
            child: child,
          );
        },
        routes: [
          GoRoute(
            name: AppRouts.fix,
            path: AppRouts.fix,
            builder: (context, state) => const FixScreen(),
            routes: [
              GoRoute(
                name: AppRouts.checkOutRepairDetails,
                path: AppRouts.checkOutRepairDetails,
                builder: (context, state) => CheckOutRepairDetails(),
              ),
              GoRoute(
                name: AppRouts.checkOutRepairCustomerInfo,
                path: AppRouts.checkOutRepairCustomerInfo,
                builder: (context, state) => const CheckOutRepairCustomerInfo(),
              ),
              GoRoute(
                name: AppRouts.checkOutRepairConfirm,
                path: AppRouts.checkOutRepairConfirm,
                builder: (context, state) => const CheckOutRepairConfirm(),
              ),
              GoRoute(
                name: AppRouts.fixPindingServices,
                path: AppRouts.fixPindingServices,
                builder: (context, state) => const FixPindingServices(),
              ),
              GoRoute(
                name: AppRouts.fixHistory,
                path: AppRouts.fixHistory,
                builder: (context, state) => const FixHistory(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}
