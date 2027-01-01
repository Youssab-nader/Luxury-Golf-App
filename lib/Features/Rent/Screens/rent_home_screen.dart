import 'package:flutter/material.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/core/Components/service_first_screen.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

class RentScreen extends StatefulWidget {
  const RentScreen({super.key});

  @override
  State<RentScreen> createState() => _RentScreen();
}

class _RentScreen extends State<RentScreen> {
  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final activeCount = rent.activeUserRequests.length;
    final historyCount = rent.historyUserRequests.length;

    return ServiceFirstScreen(
      topImagePath: 'assets/images/rent_service_card.png',
      svgImagePath: 'assets/icons/white_golf_car.svg',
      mainText: 'Rent Service',
      subText: 'Let’s find your next ride',
      mainIconColor: AppColors.green0049,
      navScreenName: AppRouts.rentingDateScreen,
      pendingRouteName: AppRouts.rentPendingServices,
      historyRouteName: AppRouts.rentHistory,
      pendingTitle: 'Active & Pending',
      pendingSubtitle: '$activeCount active rentals',
      historyTitle: 'Rental History',
      historySubtitle: '$historyCount past rentals',
    );
  }
}
