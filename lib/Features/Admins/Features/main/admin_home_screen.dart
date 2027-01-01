import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Auth/Controllers/auth_controller.dart';
import 'package:luxury_golf_app/Features/Notifications/Controllers/notification_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/core/Widgets/clickable_card.dart';
import 'package:luxury_golf_app/core/Widgets/data_card.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class AdminsHomeScreen extends StatelessWidget {
  const AdminsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final unreadAdmin =
        context.watch<NotificationController>().unreadAdminCount;
    final totalCars = rent.allFleetCars.length;
    final activeRequests = rent.analytics?.activeRequestsCount ?? 0;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: EdgeInsets.all(24.r),
              width: MediaQuery.of(context).size.width,
              decoration: const BoxDecoration(color: AppColors.blue155),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Admin Portal',
                              style: AppTextStyles.whiteFFFw400s24,
                            ),
                            Text(
                              'Golf Cart Service Management',
                              style: AppTextStyles.blueE7Fw400s14,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Logout',
                        onPressed: () async {
                          await context.read<AuthController>().logout();
                          if (!context.mounted) return;
                          context.goNamed(AppRouts.login);
                        },
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: AppColors.white,
                          size: 24,
                        ),
                      ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          IconButton(
                            onPressed:
                                () => context.pushNamed(
                                  AppRouts.adminNotifications,
                                ),
                            icon: const Icon(
                              Icons.notifications_outlined,
                              color: AppColors.white,
                              size: 28,
                            ),
                          ),
                          if (unreadAdmin > 0)
                            Positioned(
                              right: 6,
                              top: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 1,
                                ),
                                decoration: const BoxDecoration(
                                  color: AppColors.redE70,
                                  shape: BoxShape.circle,
                                ),
                                constraints: const BoxConstraints(
                                  minWidth: 16,
                                  minHeight: 16,
                                ),
                                child: Text(
                                  unreadAdmin > 9 ? '9+' : '$unreadAdmin',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: AppColors.white,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                  const HightSpacing(hight: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      DataCardWidget(
                        text: 'Total Cars',
                        number: '$totalCars',
                      ),
                      DataCardWidget(
                        text: 'Active Rent',
                        number: '$activeRequests',
                      ),
                      const DataCardWidget(
                        text: 'Staff',
                        number: '10',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const HightSpacing(hight: 16),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.r),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Management Categories',
                      style: AppTextStyles.grey4A5w400s14,
                    ),
                    const HightSpacing(hight: 16),
                    ClickableCardWidget(
                      mainText: 'Add New Cars',
                      subTex: 'Register fleet vehicles',
                      svgPath: 'assets/icons/golf_ca_155DFCr_icon.svg',
                      bordersColor: AppColors.blueC6D,
                      containerColor: AppColors.blueEEF,
                      iconColor: AppColors.blue4F3,
                      onPress: () => context.pushNamed(AppRouts.addNewCar),
                    ),
                    const HightSpacing(hight: 16),
                    ClickableCardWidget(
                      mainText: 'Rental Requests',
                      subTex: 'Approve, reject & track rent bookings',
                      svgPath: 'assets/icons/requests_Icon.svg',
                      bordersColor: AppColors.orangeFFD,
                      containerColor: AppColors.orangeFFD,
                      iconColor: AppColors.orangeF54,
                      onPress:
                          () => context.pushNamed(AppRouts.adminRentRequests),
                    ),
                    const HightSpacing(hight: 16),
                    // TODO #22: Support-assisted booking
                    ClickableCardWidget(
                      mainText: 'Place Service for Customer',
                      subTex: 'Create a rental booking via support',
                      svgPath: 'assets/icons/golf_car_icon.svg',
                      bordersColor: AppColors.blueB4E,
                      containerColor: AppColors.blueE7F,
                      iconColor: AppColors.blue044,
                      onPress:
                          () => context.pushNamed(AppRouts.adminCreateRent),
                    ),
                    const HightSpacing(hight: 16),
                    ClickableCardWidget(
                      mainText: 'Rent Analysis & Car Stats',
                      subTex: 'Fleet usage, revenue & car history',
                      svgPath: 'assets/icons/reports_icon.svg',
                      bordersColor: AppColors.greenB9F,
                      containerColor: AppColors.greenECF,
                      iconColor: AppColors.green007,
                      onPress:
                          () => context.pushNamed(AppRouts.adminRentAnalysis),
                    ),
                    const HightSpacing(hight: 16),
                    ClickableCardWidget(
                      mainText: 'Employee Accounts',
                      subTex: 'Update, Delete, Add accounts',
                      svgPath: 'assets/icons/add_emp_icon.svg',
                      bordersColor: AppColors.redFCC,
                      containerColor: AppColors.redFCC,
                      iconColor: AppColors.redE70,
                      onPress: () => context.pushNamed(AppRouts.seeEmpAccounts),
                    ),
                    const HightSpacing(hight: 16),
                    // Spare Parts card intentionally removed per TODO #14
                    ClickableCardWidget(
                      mainText: 'Work Hours',
                      subTex: 'Change Work Hours',
                      svgPath: 'assets/icons/work_hours_icon.svg',
                      bordersColor: AppColors.greenF0F,
                      containerColor: AppColors.greenF0F,
                      iconColor: AppColors.green009,
                      onPress: () {},
                    ),
                    const HightSpacing(hight: 16),
                    ClickableCardWidget(
                      mainText: 'Settings',
                      subTex: 'System configuration',
                      svgPath: 'assets/icons/setings_icon.svg',
                      bordersColor: AppColors.greyE5E,
                      containerColor: AppColors.greyE5E,
                      iconColor: AppColors.grey4A5,
                      onPress: () {},
                    ),
                    const HightSpacing(hight: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
