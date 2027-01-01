import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geocoding/geocoding.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Location_Picker/flutter_map_picker_service.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Components/data_card.dart';
import 'package:luxury_golf_app/core/Components/screen_header_widget.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Models/validations_config.dart';
import 'package:luxury_golf_app/core/Widgets/bottom_widget.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/Widgets/text_field_widget.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

/// Admin/Customer Support: Place a Rent Service for a Customer (TODO #22).
class AdminCreateRentScreen extends StatefulWidget {
  const AdminCreateRentScreen({super.key});

  @override
  State<AdminCreateRentScreen> createState() => _AdminCreateRentScreenState();
}

class _AdminCreateRentScreenState extends State<AdminCreateRentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  String _pickupTime = '9:00 AM';
  String? _location;
  double? _lat;
  double? _lng;
  CompanyCarModel? _selectedCar;
  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final availableCars =
        rent.allFleetCars.where((c) => c.isAvailable).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const ScreenHeaderWidget(
                  mainText: 'Place Rent Service',
                  subText: 'Book a golf cart on behalf of a customer',
                  color: AppColors.blue0026,
                ),
                Padding(
                  padding: EdgeInsets.all(16.r),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _CardBox(
                        title: 'Customer Details',
                        children: [
                          TextFieldWidget(
                            labelText: 'Customer Full Name',
                            hintText: 'e.g. Mohamed Ali',
                            starIcon: ' *',
                            textController: _nameCtrl,
                            validationString: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Enter customer name';
                              }
                              return null;
                            },
                          ),
                          const HightSpacing(hight: 10),
                          TextFieldWidget(
                            labelText: 'Phone Number',
                            hintText: '01012345678',
                            starIcon: ' *',
                            textController: _phoneCtrl,
                            validationString:
                                ValidationsConfig.phoneValidation(),
                          ),
                          const HightSpacing(hight: 10),
                          GestureDetector(
                            onTap: _pickLocation,
                            child: DataSelectionWidget(
                              labelText: 'Delivery / Pickup Location *',
                              selectionTitle:
                                  _location ?? 'Tap to choose on map',
                              suffixWidget: SvgPicture.asset(
                                'assets/icons/location_icon.svg',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const HightSpacing(hight: 14),
                      _CardBox(
                        title: 'Rental Period & Cart',
                        children: [
                          GestureDetector(
                            onTap: _pickStartDate,
                            child: DataSelectionWidget(
                              labelText: 'Start Date *',
                              selectionTitle:
                                  _startDate != null
                                      ? RentFormatters.shortDate(_startDate!)
                                      : 'Select start date',
                              suffixWidget: SvgPicture.asset(
                                'assets/icons/date_icon.svg',
                              ),
                            ),
                          ),
                          const HightSpacing(hight: 10),
                          GestureDetector(
                            onTap: _pickEndDate,
                            child: DataSelectionWidget(
                              labelText: 'End Date *',
                              selectionTitle:
                                  _endDate != null
                                      ? RentFormatters.shortDate(_endDate!)
                                      : 'Select end date',
                              suffixWidget: SvgPicture.asset(
                                'assets/icons/date_icon.svg',
                              ),
                            ),
                          ),
                          const HightSpacing(hight: 10),
                          Text(
                            'Pickup Time',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.grey364,
                            ),
                          ),
                          const HightSpacing(hight: 5),
                          DropdownButtonFormField<String>(
                            initialValue: _pickupTime,
                            items:
                                RentController.availablePickupTimes
                                    .map(
                                      (t) => DropdownMenuItem(
                                        value: t,
                                        child: Text(t),
                                      ),
                                    )
                                    .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _pickupTime = val);
                              }
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          ),
                          const HightSpacing(hight: 10),
                          Text(
                            'Select Golf Cart *',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.grey364,
                            ),
                          ),
                          const HightSpacing(hight: 5),
                          DropdownButtonFormField<CompanyCarModel>(
                            initialValue: _selectedCar,
                            isExpanded: true,
                            hint: const Text('Choose available cart'),
                            items:
                                availableCars
                                    .map(
                                      (c) => DropdownMenuItem(
                                        value: c,
                                        child: Text(
                                          '${c.id} — ${c.displayName} (${RentFormatters.currency(c.rentPricePerDay)}/day)',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                            onChanged:
                                (val) => setState(() => _selectedCar = val),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                            ),
                          ),
                          const HightSpacing(hight: 10),
                          TextFieldWidget(
                            labelText: 'Support Notes',
                            hintText: 'Optional call notes or instructions...',
                            maxLines: 3,
                            textController: _notesCtrl,
                          ),
                        ],
                      ),
                      const HightSpacing(hight: 20),
                      SizedBox(
                        width: double.infinity,
                        child: BottomWidget(
                          text:
                              _submitting
                                  ? 'Creating...'
                                  : 'Create Approved Rental',
                          bottomWidth: 343,
                          bottomHight: 50,
                          r: 12,
                          backgroundColor: AppColors.green007,
                          onPressed: () {
                            if (!_submitting) _submit(rent);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) {
      setState(() {
        _startDate = picked;
        if (_endDate != null && !_endDate!.isAfter(picked)) _endDate = null;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final base =
        _startDate != null
            ? _startDate!.add(const Duration(days: 1))
            : DateTime.now().add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate ?? base,
      firstDate: base,
      lastDate: DateTime.now().add(const Duration(days: 181)),
    );
    if (picked != null) setState(() => _endDate = picked);
  }

  Future<void> _pickLocation() async {
    final result = await FlutterMapPickerService().pickLocation(context);
    if (result == null) return;
    String addr =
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
        if (parts.isNotEmpty) addr = parts.join(', ');
      }
    } catch (_) {}
    setState(() {
      _location = addr;
      _lat = result.latitude;
      _lng = result.longitude;
    });
  }

  Future<void> _submit(RentController rent) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_location == null) {
      _toast('Please pick a location');
      return;
    }
    if (_startDate == null || _endDate == null) {
      _toast('Please select start and end dates');
      return;
    }
    if (_selectedCar == null) {
      _toast('Please select a golf cart');
      return;
    }

    setState(() => _submitting = true);
    try {
      final created = await rent.submitSupportBooking(
        car: _selectedCar!,
        customerName: _nameCtrl.text.trim(),
        customerPhone: _phoneCtrl.text.trim(),
        location: _location!,
        latitude: _lat,
        longitude: _lng,
        startDate: _startDate!,
        endDate: _endDate!,
        pickupTime: _pickupTime,
        notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      );
      if (!mounted) return;
      _toast('Created ${created.id} for ${created.customerName}');
      context.pop();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
}

class _CardBox extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _CardBox({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
            title,
            style: TextStyle(
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blue101,
            ),
          ),
          const HightSpacing(hight: 12),
          ...children,
        ],
      ),
    );
  }
}
