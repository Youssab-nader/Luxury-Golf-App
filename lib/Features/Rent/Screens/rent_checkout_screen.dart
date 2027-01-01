import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Location_Picker/flutter_map_picker_service.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Components/data_card.dart';
import 'package:luxury_golf_app/core/Config/app_keys_config.dart';
import 'package:luxury_golf_app/core/Data/Local_data/local_storage_service.dart';
import 'package:luxury_golf_app/core/Models/validations_config.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/Widgets/text_field_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_fonts.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class RentCheckoutScreen extends StatefulWidget {
  const RentCheckoutScreen({super.key});

  @override
  State<RentCheckoutScreen> createState() => _RentCheckoutScreenState();
}

class _RentCheckoutScreenState extends State<RentCheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _notesController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final savedName =
        PreferencesManager().getString(key: AppKeysConfig.userNameKey) ?? '';
    final savedPhone =
        PreferencesManager().getString(key: AppKeysConfig.userPhoneNumKey) ??
        '';
    _nameController.text = savedName;
    _phoneController.text = savedPhone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final car = rent.selectedCar;
    if (car == null || rent.startDate == null || rent.endDate == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Confirm Booking')),
        body: RentEmptyState(
          icon: Icons.shopping_bag_outlined,
          title: 'No cart selected',
          subtitle: 'Pick your rental dates and select a golf cart first.',
          actionLabel: 'Choose Dates',
          onAction: () => context.goNamed(AppRouts.rentingDateScreen),
        ),
      );
    }

    final days = rent.totalDays;
    final total = rent.estimatedTotalCost;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Confirm Booking',
          style: AppTextStyles.blue101w400s16.copyWith(
            fontFamily: AppFonts.secondFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 28.h),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cart & Dates Summary Card
              Container(
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.greyE5E),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CarImageView(
                      car: car,
                      width: 96.w,
                      height: 82.h,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    const WidthSpacing(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            car.displayName,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.blue101,
                            ),
                          ),
                          const HightSpacing(hight: 3),
                          Text(
                            '${car.id} • ${car.seatsCount}-Seater',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.grey4A5,
                            ),
                          ),
                          const HightSpacing(hight: 6),
                          Text(
                            '${RentFormatters.shortDateNoYear(rent.startDate!)} - ${RentFormatters.shortDateNoYear(rent.endDate!)} • $days ${days == 1 ? 'day' : 'days'}',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.blue144,
                            ),
                          ),
                          Text(
                            'Pickup at ${rent.pickupTime}',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.grey6A7,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const HightSpacing(hight: 16),

              // Customer details + Map location (no separate Delivery to Address card - TODO #5)
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.greyE5E),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Contact & Location',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue101,
                      ),
                    ),
                    const HightSpacing(hight: 12),
                    TextFieldWidget(
                      labelText: 'Full Name',
                      hintText: 'e.g. Ahmed Hassan',
                      starIcon: ' *',
                      textController: _nameController,
                      validationString: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const HightSpacing(hight: 10),
                    TextFieldWidget(
                      labelText: 'Phone Number',
                      hintText: '01012345678',
                      starIcon: ' *',
                      textController: _phoneController,
                      validationString: ValidationsConfig.phoneValidation(),
                    ),
                    const HightSpacing(hight: 10),
                    GestureDetector(
                      onTap: () => _pickLocation(context, rent),
                      child: DataSelectionWidget(
                        labelText: 'Location *',
                        selectionTitle:
                            rent.selectedLocation ?? 'Tap to select on map',
                        suffixWidget: SvgPicture.asset(
                          'assets/icons/location_icon.svg',
                        ),
                      ),
                    ),
                    const HightSpacing(hight: 10),
                    TextFieldWidget(
                      labelText: 'Notes (Optional)',
                      hintText: 'Any special requests or gate instructions...',
                      maxLines: 3,
                      textController: _notesController,
                    ),
                  ],
                ),
              ),
              const HightSpacing(hight: 16),

              // Payment method card (matching Figma Check out: Pay with cash)
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.greenECF,
                  borderRadius: BorderRadius.circular(14.r),
                  border: Border.all(color: AppColors.greenB9F),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Icon(
                        Icons.payments_outlined,
                        color: AppColors.green007,
                        size: 24.r,
                      ),
                    ),
                    const WidthSpacing(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Pay with cash',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green007,
                            ),
                          ),
                          const HightSpacing(hight: 2),
                          Text(
                            'No problem, feel comfortable with us',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.green0D5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.green007,
                      size: 22.r,
                    ),
                  ],
                ),
              ),
              const HightSpacing(hight: 16),

              // Total Cost Summary
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.greyF3F4,
                  borderRadius: BorderRadius.circular(14.r),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${RentFormatters.currency(car.rentPricePerDay)} × $days ${days == 1 ? 'day' : 'days'}',
                          style: AppTextStyles.grey4A5w400s14,
                        ),
                        Text(
                          RentFormatters.currency(total),
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.blue101,
                          ),
                        ),
                      ],
                    ),
                    const HightSpacing(hight: 8),
                    const Divider(color: AppColors.greyD1D, height: 1),
                    const HightSpacing(hight: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total Cost',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue101,
                          ),
                        ),
                        Text(
                          RentFormatters.currency(total),
                          style: TextStyle(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue144,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const HightSpacing(hight: 22),

              SizedBox(
                width: double.infinity,
                child: BottomWidget(
                  text: _submitting ? 'Submitting...' : 'Confirm Booking',
                  bottomWidth: 343,
                  bottomHight: 52,
                  r: 12,
                  backgroundColor: AppColors.blue144,
                  onPressed: () {
                    if (!_submitting) _submit(context, rent);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickLocation(BuildContext context, RentController rent) async {
    final result = await FlutterMapPickerService().pickLocation(context);
    if (result == null) return;
    String address =
        '${result.latitude.toStringAsFixed(4)}, ${result.longitude.toStringAsFixed(4)}';
    try {
      final marks = await placemarkFromCoordinates(
        result.latitude,
        result.longitude,
      );
      if (marks.isNotEmpty) {
        final p = marks.first;
        final parts = [
          p.street,
          p.subAdministrativeArea,
          p.administrativeArea,
        ].where((e) => e != null && e.trim().isNotEmpty).toList();
        if (parts.isNotEmpty) {
          address = parts.join(', ');
        }
      }
    } catch (_) {}
    rent.setPickupLocation(
      address: address,
      lat: result.latitude,
      lng: result.longitude,
    );
  }

  Future<void> _submit(BuildContext context, RentController rent) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (rent.selectedLocation == null || rent.selectedLocation!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a location on the map')),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await rent.submitBooking(
        customerId: 'CUST-001',
        customerName: _nameController.text.trim(),
        customerPhone: _phoneController.text.trim(),
        location: rent.selectedLocation!,
        notes:
            _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
      );
      if (!context.mounted) return;
      context.pushReplacementNamed(AppRouts.rentBookingConfirmed);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to submit booking: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }
}
