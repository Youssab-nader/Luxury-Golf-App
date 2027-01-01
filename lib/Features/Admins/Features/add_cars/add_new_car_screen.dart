import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Image_Picker/image_picker_controller.dart';
import 'package:luxury_golf_app/Features/Image_Picker/image_picker_widget.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/core/Components/screen_header_widget.dart';
import 'package:luxury_golf_app/core/Enums/num_of_seats_enum.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/Widgets/text_field_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class AddNewCarScreen extends StatefulWidget {
  const AddNewCarScreen({super.key});

  @override
  State<AddNewCarScreen> createState() => _AddNewCarScreenState();
}

class _AddNewCarScreenState extends State<AddNewCarScreen> {
  bool isFourSeats = true;

  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _carColorController = TextEditingController();
  final TextEditingController _carNumController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _yearController = TextEditingController();
  final TextEditingController _speedController = TextEditingController();
  final TextEditingController _rangeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final GlobalKey<FormState> _newCarFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _carNumController.dispose();
    _yearController.dispose();
    _brandController.dispose();
    _carColorController.dispose();
    _modelController.dispose();
    _speedController.dispose();
    _rangeController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => ImagePickerController(),
      builder: (context, child) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Form(
                key: _newCarFormKey,
                child: Column(
                  children: [
                    const ScreenHeaderWidget(
                      mainText: 'Add New Car',
                      subText: 'Register a new golf cart to the fleet',
                      color: AppColors.green34C,
                    ),
                    const HightSpacing(hight: 16),
                    Padding(
                      padding: EdgeInsets.all(16.r),
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        width: 343.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              offset: const Offset(0, 2),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Basic Information',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blue101,
                              ),
                            ),
                            const HightSpacing(hight: 16),
                            TextFieldWidget(
                              textController: _carNumController,
                              labelText: 'Car Number (Chassis number)',
                              hintText: 'EX : ZXC15651610000123',
                              starIcon: ' *',
                              validationString: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please Enter Chassis number';
                                } else if (value.trim().length != 17) {
                                  return 'Chassis number must be 17 characters';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            TextFieldWidget(
                              textController: _brandController,
                              labelText: 'Brand',
                              hintText: 'e.g., Club Car, EZGO, Yamaha',
                              starIcon: ' *',
                              validationString: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please Enter Car Brand';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            TextFieldWidget(
                              textController: _modelController,
                              labelText: 'Model',
                              hintText: 'e.g., Precedent, RXV',
                              starIcon: ' *',
                              validationString: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please Enter Car Model';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            TextFieldWidget(
                              textController: _yearController,
                              labelText: 'Year',
                              hintText: 'e.g., 2024',
                              starIcon: ' *',
                              validationString: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please Enter Year of manufacture';
                                } else if (value.trim().length != 4 ||
                                    int.tryParse(value.trim()) == null) {
                                  return 'Enter a valid 4-digit year';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16.r),
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        width: 343.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              offset: const Offset(0, 2),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/specifications_icon.svg',
                                ),
                                const WidthSpacing(width: 8),
                                Text(
                                  'Specifications & Pricing',
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.blue101,
                                  ),
                                ),
                              ],
                            ),
                            const HightSpacing(hight: 16),
                            TextFieldWidget(
                              textController: _carColorController,
                              labelText: ' Color',
                              hintText: 'e.g., Pearl White',
                              starIcon: ' *',
                              labelIconPath: 'assets/icons/color_icon.svg',
                              validationString: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please Enter Car Color';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            // TODO #18: Speed, Range (km/charge), and Price per day
                            TextFieldWidget(
                              textController: _speedController,
                              labelText: 'Top Speed (km/h)',
                              hintText: 'e.g., 40',
                              starIcon: ' *',
                              validationString: (String? value) {
                                final parsed = double.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter valid speed in km/h';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            TextFieldWidget(
                              textController: _rangeController,
                              labelText: 'Range (km/charge)',
                              hintText: 'e.g., 85',
                              starIcon: ' *',
                              validationString: (String? value) {
                                final parsed = double.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter valid range (km/charge)';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 10),
                            TextFieldWidget(
                              textController: _priceController,
                              labelText: 'Rental Price per Day (EGP)',
                              hintText: 'e.g., 1500',
                              starIcon: ' *',
                              validationString: (String? value) {
                                final parsed = double.tryParse(
                                  (value ?? '').trim(),
                                );
                                if (parsed == null || parsed <= 0) {
                                  return 'Enter valid price per day';
                                }
                                return null;
                              },
                            ),
                            const HightSpacing(hight: 12),
                            Row(
                              children: [
                                SvgPicture.asset(
                                  'assets/icons/seating_capacity_icon.svg',
                                ),
                                Text(
                                  '  Seating Capacity',
                                  style: AppTextStyles.textLabel,
                                ),
                              ],
                            ),
                            const HightSpacing(hight: 8),
                            Row(
                              children: [
                                ElevatedButton(
                                  onPressed:
                                      () => setState(() => isFourSeats = true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        isFourSeats
                                            ? AppColors.blueBED
                                            : AppColors.white,
                                    shadowColor: AppColors.white,
                                  ),
                                  child: Text(
                                    '4-Seats',
                                    style: AppTextStyles.grey4A5w400s14
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                                const WidthSpacing(width: 10),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                        isFourSeats
                                            ? AppColors.white
                                            : AppColors.blueBED,
                                    shadowColor: AppColors.white,
                                  ),
                                  onPressed:
                                      () => setState(() => isFourSeats = false),
                                  child: Text(
                                    '6-Seats',
                                    style: AppTextStyles.grey4A5w400s14
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(16.r),
                      child: Container(
                        padding: EdgeInsets.all(20.r),
                        width: 343.w,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              offset: const Offset(0, 2),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Upload photos (optional)',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.blue101,
                              ),
                            ),
                            const HightSpacing(hight: 16),
                            const ImagePickerWidget(),
                          ],
                        ),
                      ),
                    ),
                    const HightSpacing(hight: 12),
                    BottomWidget(
                      text: 'Add Golf Cart to Fleet',
                      bottomWidth: 320,
                      bottomHight: 52,
                      backgroundColor: AppColors.green34C,
                      r: 14,
                      onPressed: () async {
                        final imageCtrl =
                            context.read<ImagePickerController>();
                        if (!(_newCarFormKey.currentState?.validate() ??
                            false)) {
                          return;
                        }
                        final numOfSeats =
                            isFourSeats ? NumOfSeats.f4 : NumOfSeats.s6;
                        final newCar = CompanyCarModel(
                          modelYear: _yearController.text.trim(),
                          brandName: _brandController.text.trim(),
                          model: _modelController.text.trim(),
                          color: _carColorController.text.trim(),
                          chassisNum: _carNumController.text.trim(),
                          numOfSeats: numOfSeats,
                          isAvailable: true,
                          speedKmh: double.parse(_speedController.text.trim()),
                          rangeKmPerCharge: double.parse(
                            _rangeController.text.trim(),
                          ),
                          rentPricePerDay: double.parse(
                            _priceController.text.trim(),
                          ),
                          assetImagePath: 'assets/images/rent_service_card.png',
                          imagesPaths: imageCtrl.images,
                        );

                        await context.read<RentController>().addFleetCar(
                          newCar,
                        );

                        if (!context.mounted) return;
                        showModalBottomSheet(
                          context: context,
                          builder: (sheetCtx) {
                            return Container(
                              width: MediaQuery.of(sheetCtx).size.width,
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 23.h,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  SvgPicture.asset(
                                    'assets/icons/success_icon.svg',
                                  ),
                                  const HightSpacing(hight: 18),
                                  Text(
                                    'New car added successfully',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      color: AppColors.green00A,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const HightSpacing(hight: 8),
                                  Text(
                                    '${newCar.id} is ready to rent now at ${newCar.rentPricePerDay.toInt()} EGP/day',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.grey4A5w400s14
                                        .copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  const HightSpacing(hight: 18),
                                  BottomWidget(
                                    text: 'Return to Main Page',
                                    onPressed:
                                        () => context.goNamed(
                                          AppRouts.adminsHome,
                                        ),
                                    bottomWidth: 311,
                                    bottomHight: 44,
                                  ),
                                  const HightSpacing(hight: 12),
                                  BottomWidget(
                                    text: 'Add another car',
                                    onPressed:
                                        () => context.pushReplacementNamed(
                                          AppRouts.addNewCar,
                                        ),
                                    bottomWidth: 311,
                                    bottomHight: 44,
                                    backgroundColor: AppColors.white,
                                    foregroundColor: AppColors.black,
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                    const HightSpacing(hight: 24),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
