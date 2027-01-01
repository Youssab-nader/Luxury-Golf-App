import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/core/Widgets/arrow_back_widget.dart';
import 'package:luxury_golf_app/core/Widgets/service_categories_card.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';

class ServiceFirstScreen extends StatefulWidget {
  final String topImagePath;
  final String svgImagePath;
  final String mainText;
  final String subText;
  final LinearGradient mainIconColor;
  final String navScreenName;
  final String pendingRouteName;
  final String historyRouteName;
  final String pendingTitle;
  final String pendingSubtitle;
  final String historyTitle;
  final String historySubtitle;

  const ServiceFirstScreen({
    super.key,
    required this.topImagePath,
    required this.svgImagePath,
    required this.mainText,
    required this.subText,
    required this.mainIconColor,
    required this.navScreenName,
    this.pendingRouteName = AppRouts.fixPindingServices,
    this.historyRouteName = AppRouts.fixHistory,
    this.pendingTitle = 'Pending service',
    this.pendingSubtitle = 'Pending services',
    this.historyTitle = 'Service History',
    this.historySubtitle = 'Past repairs',
  });

  @override
  State<ServiceFirstScreen> createState() => _ServiceFirstScreenState();
}

class _ServiceFirstScreenState extends State<ServiceFirstScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Image.asset(
                  widget.topImagePath,
                  width: double.infinity,
                  height: 256.h,
                  fit: BoxFit.cover,
                ),
                const Positioned(top: 36, left: 10, child: ArrowBack()),
              ],
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(18.w, 40.h, 18.w, 40.h),
              child: Column(
                children: [
                  ServiceCategoryCard(
                    gradientColor: widget.mainIconColor,
                    mainText: widget.mainText,
                    subText: widget.subText,
                    svgIconPath: widget.svgImagePath,
                    cardWidth: 339,
                    onTap: () {
                      context.pushNamed(widget.navScreenName);
                    },
                  ),
                  const HightSpacing(hight: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ServiceCategoryCard(
                        gradientColor: AppColors.green3101,
                        mainText: widget.pendingTitle,
                        subText: widget.pendingSubtitle,
                        svgIconPath: 'assets/icons/pinding_icon.svg',
                        cardWidth: 162,
                        onTap: () {
                          context.pushNamed(widget.pendingRouteName);
                        },
                      ),
                      ServiceCategoryCard(
                        gradientColor: AppColors.orangeFFF5,
                        mainText: widget.historyTitle,
                        subText: widget.historySubtitle,
                        svgIconPath: 'assets/icons/history_Icon.svg',
                        cardWidth: 162,
                        onTap: () {
                          context.pushNamed(widget.historyRouteName);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
