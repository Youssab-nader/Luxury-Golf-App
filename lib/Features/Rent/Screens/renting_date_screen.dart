import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Components/data_card.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_fonts.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class DateOfRentingScreen extends StatefulWidget {
  const DateOfRentingScreen({super.key});

  @override
  State<DateOfRentingScreen> createState() => _DateOfRentingScreenState();
}

class _DateOfRentingScreenState extends State<DateOfRentingScreen> {
  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final startDate = rent.startDate;
    final endDate = rent.endDate;
    final totalDays = rent.totalDays;
    final canProceed = startDate != null && endDate != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select Rental Period',
          style: AppTextStyles.blue101w400s16.copyWith(
            fontFamily: AppFonts.secondFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose your rental dates and pickup time to see available carts.',
              style: AppTextStyles.grey4A5w400s14,
            ),
            const HightSpacing(hight: 16),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Rental Dates', style: AppTextStyles.bottomTextStyle),
                  const HightSpacing(hight: 14),
                  GestureDetector(
                    onTap: () => _showStartDatePicker(context, rent),
                    child: DataSelectionWidget(
                      labelText: 'Start Date',
                      selectionTitle:
                          startDate != null
                              ? RentFormatters.shortDate(startDate)
                              : 'Choose your starting Date',
                      suffixWidget: SvgPicture.asset(
                        'assets/icons/date_icon.svg',
                      ),
                    ),
                  ),
                  const HightSpacing(hight: 14),
                  GestureDetector(
                    onTap: () => _showEndDatePicker(context, rent),
                    child: DataSelectionWidget(
                      labelText: 'End Date',
                      selectionTitle:
                          endDate != null
                              ? RentFormatters.shortDate(endDate)
                              : 'Choose your ending Date',
                      suffixWidget: SvgPicture.asset(
                        'assets/icons/date_icon.svg',
                      ),
                    ),
                  ),
                  const HightSpacing(hight: 14),
                  Text('Pickup Time', style: AppTextStyles.textLabel),
                  const HightSpacing(hight: 6),
                  DropdownButtonFormField<String>(
                    initialValue: rent.pickupTime,
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(color: AppColors.greyADA),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.r),
                        borderSide: const BorderSide(color: AppColors.greyADA),
                      ),
                    ),
                    items:
                        RentController.availablePickupTimes
                            .map(
                              (t) => DropdownMenuItem(value: t, child: Text(t)),
                            )
                            .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        rent.setRentalPeriod(time: value);
                      }
                    },
                  ),
                  const HightSpacing(hight: 18),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(14.r),
                    decoration: BoxDecoration(
                      color: AppColors.greyF3F4,
                      border: Border.all(color: AppColors.greyD1D),
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _PeriodSummaryCell(
                              label: 'From',
                              value:
                                  startDate != null
                                      ? RentFormatters.shortDateNoYear(
                                        startDate,
                                      )
                                      : 'Start',
                            ),
                            Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.grey6A7,
                              size: 18.r,
                            ),
                            _PeriodSummaryCell(
                              label: 'To',
                              value:
                                  endDate != null
                                      ? RentFormatters.shortDateNoYear(endDate)
                                      : 'End',
                            ),
                          ],
                        ),
                        const HightSpacing(hight: 10),
                        const Divider(color: AppColors.greyD1D, height: 1),
                        const HightSpacing(hight: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Total', style: AppTextStyles.grey4A5w400s14),
                            Text(
                              totalDays > 0
                                  ? '$totalDays ${totalDays == 1 ? 'day' : 'days'}'
                                  : '--',
                              style: AppTextStyles.blue044w400s16.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const HightSpacing(hight: 18),
            Container(
              padding: EdgeInsets.all(16.r),
              decoration: BoxDecoration(
                color: AppColors.blueE7F,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.blueB4E),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.asset('assets/icons/worning_icon.svg'),
                  const WidthSpacing(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select your rental period to see available carts.',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.blue1C3,
                          ),
                        ),
                        const HightSpacing(hight: 4),
                        Text(
                          'Daily rentals give you all-day access to your cart. Note: requests cannot be modified after submission, only cancelled while pending.',
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: AppColors.blue044,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const HightSpacing(hight: 28),
            SizedBox(
              width: double.infinity,
              child: BottomWidget(
                text: 'View Available Carts',
                bottomWidth: 343,
                bottomHight: 50,
                r: 12,
                backgroundColor:
                    canProceed ? AppColors.blue144 : AppColors.greyADA,
                onPressed: () {
                  if (!canProceed) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please select start and end dates first'),
                      ),
                    );
                    return;
                  }
                  context.pushNamed(AppRouts.rentAvailableCarts);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showStartDatePicker(
    BuildContext context,
    RentController rent,
  ) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: rent.startDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) {
      await rent.setRentalPeriod(start: picked);
    }
  }

  Future<void> _showEndDatePicker(
    BuildContext context,
    RentController rent,
  ) async {
    final base =
        rent.startDate != null
            ? rent.startDate!.add(const Duration(days: 1))
            : DateTime.now().add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate:
          (rent.endDate != null && !rent.endDate!.isBefore(base))
              ? rent.endDate!
              : base,
      firstDate: base,
      lastDate: DateTime.now().add(const Duration(days: 181)),
    );
    if (picked != null) {
      await rent.setRentalPeriod(end: picked);
    }
  }
}

class _PeriodSummaryCell extends StatelessWidget {
  final String label;
  final String value;

  const _PeriodSummaryCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: AppColors.grey6A7),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.blue0026,
          ),
        ),
      ],
    );
  }
}
