import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_fonts.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class AvailableCartsScreen extends StatelessWidget {
  const AvailableCartsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final cars = rent.availableCars;
    final days = rent.totalDays;
    final dateLabel =
        (rent.startDate != null && rent.endDate != null)
            ? '${RentFormatters.shortDateNoYear(rent.startDate!)} - ${RentFormatters.shortDateNoYear(rent.endDate!)}'
            : 'All Dates';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Available Golf Carts',
          style: AppTextStyles.blue101w400s16.copyWith(
            fontFamily: AppFonts.secondFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
            child: Column(
              children: [
                // Selected period bar (tap to adjust dates)
                InkWell(
                  borderRadius: BorderRadius.circular(12.r),
                  onTap: () => context.pop(),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 14.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blueE7F,
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: AppColors.blueB4E),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 16.r,
                          color: AppColors.blue144,
                        ),
                        const WidthSpacing(width: 8),
                        Expanded(
                          child: Text(
                            '$dateLabel  •  $days ${days == 1 ? 'day' : 'days'}  •  ${rent.pickupTime}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blue0026,
                            ),
                          ),
                        ),
                        Text(
                          'Edit',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue144,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const HightSpacing(hight: 12),
                // Seat filter tabs (All / 4-Seater / 6-Seater)
                Row(
                  children: [
                    _SeatFilterChip(
                      label: 'All',
                      selected: rent.selectedSeatsFilter == null,
                      onTap: () => rent.setSeatsFilter(null),
                    ),
                    const WidthSpacing(width: 8),
                    _SeatFilterChip(
                      label: '4-Seater',
                      selected: rent.selectedSeatsFilter == 4,
                      onTap: () => rent.setSeatsFilter(4),
                    ),
                    const WidthSpacing(width: 8),
                    _SeatFilterChip(
                      label: '6-Seater',
                      selected: rent.selectedSeatsFilter == 6,
                      onTap: () => rent.setSeatsFilter(6),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child:
                cars.isEmpty
                    ? RentEmptyState(
                      icon: Icons.electric_car_outlined,
                      title: 'No carts available',
                      subtitle:
                          'Try choosing different dates or seat capacity to view available golf carts.',
                      actionLabel: 'Change Dates',
                      onAction: () => context.pop(),
                    )
                    : ListView.builder(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                      itemCount: cars.length,
                      itemBuilder: (context, index) {
                        final car = cars[index];
                        return RentalCarCard(
                          car: car,
                          days: days,
                          isSelected: rent.selectedCar?.id == car.id,
                          onSelect: () {
                            // TODO #4: Skip deleted View Car screen -> go straight to checkout
                            rent.selectCar(car);
                            context.pushNamed(AppRouts.rentCheckout);
                          },
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}

class _SeatFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _SeatFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 10.h),
          decoration: BoxDecoration(
            color: selected ? AppColors.blue0026 : AppColors.greyF3F4,
            borderRadius: BorderRadius.circular(10.r),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.grey4A5,
            ),
          ),
        ),
      ),
    );
  }
}
