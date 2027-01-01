import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_golf_app/core/Config/months_config.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';

class RentFormatters {
  static String shortDate(DateTime date) {
    final month = MonthsConfig.fromNumberToMonth(date.month);
    final shortMonth = month.length > 3 ? month.substring(0, 3) : month;
    return '$shortMonth ${date.day}, ${date.year}';
  }

  static String shortDateNoYear(DateTime date) {
    final month = MonthsConfig.fromNumberToMonth(date.month);
    final shortMonth = month.length > 3 ? month.substring(0, 3) : month;
    return '$shortMonth ${date.day}';
  }

  static String currency(double amount) {
    if (amount == amount.roundToDouble()) {
      return '${amount.toInt()} EGP';
    }
    return '${amount.toStringAsFixed(2)} EGP';
  }
}

class StatusBadge extends StatelessWidget {
  final ServiceRequestStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: status.backgroundColor,
        borderRadius: BorderRadius.circular(999.r),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: status.textColor,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class RentLifecycleStepper extends StatelessWidget {
  final ServiceRequestStatus status;
  const RentLifecycleStepper({super.key, required this.status});

  int get _currentStep {
    switch (status) {
      case ServiceRequestStatus.pending:
        return 0;
      case ServiceRequestStatus.approved:
        return 1;
      case ServiceRequestStatus.inService:
        return 2;
      case ServiceRequestStatus.completed:
        return 3;
      case ServiceRequestStatus.rejected:
      case ServiceRequestStatus.cancelled:
        return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentStep == -1) return const SizedBox.shrink();

    const labels = ['Pending', 'Approved', 'In Service', 'Completed'];
    return Row(
      children: List.generate(labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          final leftStep = index ~/ 2;
          final completed = _currentStep > leftStep;
          return Expanded(
            child: Container(
              height: 2.h,
              color: completed ? AppColors.blue155 : AppColors.greyE5E,
            ),
          );
        }
        final step = index ~/ 2;
        final isDone = _currentStep >= step;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18.r,
              height: 18.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? AppColors.blue155 : AppColors.white,
                border: Border.all(
                  color: isDone ? AppColors.blue155 : AppColors.greyD1D,
                  width: 1.5,
                ),
              ),
              child:
                  isDone
                      ? Icon(Icons.check, size: 11.r, color: AppColors.white)
                      : null,
            ),
            const HightSpacing(hight: 4),
            Text(
              labels[step],
              style: TextStyle(
                fontSize: 9.sp,
                fontWeight: isDone ? FontWeight.w600 : FontWeight.w400,
                color: isDone ? AppColors.blue101 : AppColors.grey6A7,
              ),
            ),
          ],
        );
      }),
    );
  }
}

class CarImageView extends StatelessWidget {
  final CompanyCarModel car;
  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  const CarImageView({
    super.key,
    required this.car,
    required this.height,
    this.width,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    Widget img;
    if (car.imagesPaths.isNotEmpty) {
      img = Image.file(
        car.imagesPaths.first,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
      );
    } else if (car.imageUrl != null && car.imageUrl!.trim().isNotEmpty) {
      img = Image.network(
        car.imageUrl!,
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) => Image.asset(
              'assets/images/rent_service_card.png',
              height: height,
              width: width ?? double.infinity,
              fit: BoxFit.cover,
            ),
      );
    } else {
      img = Image.asset(
        car.assetImagePath ?? 'assets/images/rent_service_card.png',
        height: height,
        width: width ?? double.infinity,
        fit: BoxFit.cover,
      );
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }
}

/// Redesigned Rental Car Card (TODO #3):
/// - No "Features" list
/// - Range shown as `km/charge`
/// - Direct `Select Cart` action (skips deleted View Car screen, TODO #4)
class RentalCarCard extends StatelessWidget {
  final CompanyCarModel car;
  final int days;
  final VoidCallback onSelect;
  final bool isSelected;

  const RentalCarCard({
    super.key,
    required this.car,
    required this.days,
    required this.onSelect,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    final total = car.rentPricePerDay * (days < 1 ? 1 : days);
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(
          color: isSelected ? AppColors.blue155 : AppColors.greyE5E,
          width: isSelected ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              CarImageView(
                car: car,
                height: 155.h,
                borderRadius: BorderRadius.vertical(top: Radius.circular(15.r)),
              ),
              Positioned(
                top: 10.h,
                left: 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color: AppColors.blue0026.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    car.id,
                    style: TextStyle(
                      color: AppColors.white,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 10.h,
                right: 10.w,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    color:
                        car.isAvailable ? AppColors.greenDCF : AppColors.redFEE,
                    borderRadius: BorderRadius.circular(999.r),
                  ),
                  child: Text(
                    car.isAvailable ? 'Available' : 'Unavailable',
                    style: TextStyle(
                      color:
                          car.isAvailable
                              ? AppColors.green008
                              : AppColors.redB91,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(14.r),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            car.displayName,
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.blue101,
                            ),
                          ),
                          const HightSpacing(hight: 2),
                          Text(
                            '${car.modelYear} • ${car.color}',
                            style: AppTextStyles.grey4A5w400s14.copyWith(
                              fontSize: 12.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (car.carRate != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.amberFEF,
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.star_rounded,
                              size: 14.r,
                              color: AppColors.amberD97,
                            ),
                            const WidthSpacing(width: 2),
                            Text(
                              car.carRate!.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.blue101,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const HightSpacing(hight: 12),
                Row(
                  children: [
                    _SpecPill(
                      icon: Icons.event_seat_rounded,
                      label: '${car.seatsCount} Seats',
                    ),
                    const WidthSpacing(width: 8),
                    _SpecPill(
                      icon: Icons.speed_rounded,
                      label: '${car.speedKmh.toInt()} km/h',
                    ),
                    const WidthSpacing(width: 8),
                    Expanded(
                      child: _SpecPill(
                        icon: Icons.battery_charging_full_rounded,
                        label: '${car.rangeKmPerCharge.toInt()} km/charge',
                      ),
                    ),
                  ],
                ),
                const HightSpacing(hight: 14),
                const Divider(color: AppColors.greyE5E, height: 1),
                const HightSpacing(hight: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${RentFormatters.currency(car.rentPricePerDay)} / day',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue0026,
                          ),
                        ),
                        if (days > 0)
                          Text(
                            'Total for $days ${days == 1 ? 'day' : 'days'}: ${RentFormatters.currency(total)}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.grey4A5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: car.isAvailable ? onSelect : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue144,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: 18.w,
                          vertical: 10.h,
                        ),
                      ),
                      child: Text(
                        isSelected ? 'Selected' : 'Select Cart',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SpecPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.greyF3F4,
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14.r, color: AppColors.blue044),
          const WidthSpacing(width: 4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.grey364,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RentEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const RentEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.r),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(20.r),
              decoration: const BoxDecoration(
                color: AppColors.blueE7F,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 42.r, color: AppColors.blue144),
            ),
            const HightSpacing(hight: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blue101,
              ),
            ),
            const HightSpacing(hight: 8),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTextStyles.grey4A5w400s14,
            ),
            if (actionLabel != null && onAction != null) ...[
              const HightSpacing(hight: 20),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.blue144,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: 22.w,
                    vertical: 12.h,
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
