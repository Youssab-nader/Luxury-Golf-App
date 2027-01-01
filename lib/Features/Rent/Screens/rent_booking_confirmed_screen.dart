import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class RentBookingConfirmedScreen extends StatelessWidget {
  const RentBookingConfirmedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final req = rent.lastCreatedRequest;

    if (req == null) {
      return Scaffold(
        body: RentEmptyState(
          icon: Icons.check_circle_outline_rounded,
          title: 'Booking submitted',
          subtitle: 'Check your active rentals to track request status.',
          actionLabel: 'View Active Rentals',
          onAction: () => context.goNamed(AppRouts.rentPendingServices),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 32.h, 20.w, 28.h),
          child: Column(
            children: [
              SvgPicture.asset('assets/icons/true_icon.svg'),
              const HightSpacing(hight: 16),
              Text(
                'Booking Confirmed!',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue101,
                ),
              ),
              const HightSpacing(hight: 6),
              Text(
                'Your golf cart rental request has been received.',
                textAlign: TextAlign.center,
                style: AppTextStyles.grey4A5w400s14,
              ),
              const HightSpacing(hight: 22),
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.whiteF9F,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.greyE5E),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _RowItem(label: 'Rental Service ID', value: req.id),
                    _RowItem(
                      label: 'Confirmation Code',
                      value: req.confirmationCode,
                    ),
                    _RowItem(label: 'Cart', value: req.car.displayName),
                    _RowItem(
                      label: 'Duration',
                      value:
                          '${req.totalDays} ${req.totalDays == 1 ? 'day' : 'days'}',
                    ),
                    _RowItem(
                      label: 'Dates',
                      value:
                          '${RentFormatters.shortDateNoYear(req.startDate)} - ${RentFormatters.shortDateNoYear(req.endDate)}',
                    ),
                    _RowItem(label: 'Pickup Time', value: req.pickupTime),
                    _RowItem(label: 'Location', value: req.location),
                    _RowItem(label: 'Payment Method', value: req.paymentMethod),
                    _RowItem(
                      label: 'Total Cost',
                      value: RentFormatters.currency(req.totalCost),
                    ),
                    const HightSpacing(hight: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status', style: AppTextStyles.grey4A5w400s14),
                        StatusBadge(status: req.status),
                      ],
                    ),
                  ],
                ),
              ),
              const HightSpacing(hight: 24),
              SizedBox(
                width: double.infinity,
                child: BottomWidget(
                  text: 'View My Rentals',
                  bottomWidth: 335,
                  bottomHight: 48,
                  r: 12,
                  backgroundColor: AppColors.blue144,
                  onPressed: () {
                    rent.resetDraft();
                    context.goNamed(AppRouts.rentPendingServices);
                  },
                ),
              ),
              const HightSpacing(hight: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(335.w, 48.h),
                    side: const BorderSide(color: AppColors.blue144),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: () {
                    rent.resetDraft();
                    context.goNamed(AppRouts.rentingDateScreen);
                  },
                  child: const Text(
                    'Book Another Cart',
                    style: TextStyle(color: AppColors.blue144),
                  ),
                ),
              ),
              const HightSpacing(hight: 6),
              TextButton(
                onPressed: () {
                  rent.resetDraft();
                  context.goNamed(AppRouts.main);
                },
                child: const Text('Return to Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;

  const _RowItem({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.grey4A5w400s14),
          const WidthSpacing(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blue101,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
