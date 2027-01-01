import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Components/screen_header_widget.dart';
import 'package:luxury_golf_app/core/Models/car_model.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

/// Admin Rent Analysis & Company Cars Statistics (TODO #16 & TODO #17).
class AdminRentAnalysisScreen extends StatefulWidget {
  const AdminRentAnalysisScreen({super.key});

  @override
  State<AdminRentAnalysisScreen> createState() =>
      _AdminRentAnalysisScreenState();
}

class _AdminRentAnalysisScreenState extends State<AdminRentAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final analytics = rent.analytics;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeaderWidget(
              mainText: 'Rent Analysis',
              subText: 'Bookings overview & company fleet statistics',
              color: AppColors.green007,
            ),
            Container(
              color: AppColors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: AppColors.green007,
                unselectedLabelColor: AppColors.grey6A7,
                indicatorColor: AppColors.green007,
                tabs: const [
                  Tab(text: 'Bookings Analysis'),
                  Tab(text: 'Company Cars'),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _BookingsTab(
                    analytics: analytics,
                    requests: rent.allRequests,
                  ),
                  _CompanyCarsTab(
                    cars: rent.allFleetCars,
                    rent: rent,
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

class _BookingsTab extends StatelessWidget {
  final RentAnalyticsSummary? analytics;
  final List<RentServiceModel> requests;

  const _BookingsTab({required this.analytics, required this.requests});

  @override
  Widget build(BuildContext context) {
    if (analytics == null) {
      return const Center(child: CircularProgressIndicator());
    }
    final a = analytics!;
    final activeTotal = a.fourSeatActiveCount + a.sixSeatActiveCount;
    final fourPct = activeTotal == 0 ? 0.0 : a.fourSeatActiveCount / activeTotal;
    final sixPct = activeTotal == 0 ? 0.0 : a.sixSeatActiveCount / activeTotal;

    return ListView(
      padding: EdgeInsets.all(16.r),
      children: [
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Total Bookings',
                value: '${a.totalBookings}',
                color: AppColors.blue144,
              ),
            ),
            const WidthSpacing(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Active / In Rent',
                value: '${a.approvedCount + a.inServiceCount}',
                color: AppColors.green007,
              ),
            ),
          ],
        ),
        const HightSpacing(hight: 10),
        Row(
          children: [
            Expanded(
              child: _MetricCard(
                label: 'Avg. Period',
                value: '${a.averageRentalDays} days',
                color: AppColors.blue044,
              ),
            ),
            const WidthSpacing(width: 10),
            Expanded(
              child: _MetricCard(
                label: 'Completed Revenue',
                value: RentFormatters.currency(a.totalRevenue),
                color: AppColors.green008,
              ),
            ),
          ],
        ),
        const HightSpacing(hight: 16),

        // Seat distribution (matching Figma Rent details 852:3361)
        Container(
          padding: EdgeInsets.all(16.r),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: AppColors.greyE5E),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Active Seat Distribution',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue101,
                ),
              ),
              const HightSpacing(hight: 12),
              _DistributionBar(
                label: '6-Seat Carts (${a.sixSeatActiveCount})',
                pct: sixPct,
                color: AppColors.blue155,
              ),
              const HightSpacing(hight: 10),
              _DistributionBar(
                label: '4-Seat Carts (${a.fourSeatActiveCount})',
                pct: fourPct,
                color: AppColors.green007,
              ),
            ],
          ),
        ),
        const HightSpacing(hight: 18),
        Text(
          'Rent Services (${requests.length})',
          style: TextStyle(
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: AppColors.blue101,
          ),
        ),
        const HightSpacing(hight: 10),
        ...requests.map(
          (req) => Container(
            margin: EdgeInsets.only(bottom: 10.h),
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.greyE5E),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        req.id,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w800,
                          color: AppColors.green007,
                        ),
                      ),
                      Text(
                        '${req.car.displayName} • ${req.car.id}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.blue101,
                        ),
                      ),
                      Text(
                        req.customerName,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey6A7,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusBadge(status: req.status),
                    TextButton(
                      onPressed: () => _showAnalysisDetail(context, req),
                      child: const Text('View'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showAnalysisDetail(BuildContext context, RentServiceModel req) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder:
          (ctx) => Padding(
            padding: EdgeInsets.all(20.r),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rent Service Details — ${req.id}',
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue101,
                  ),
                ),
                const HightSpacing(hight: 12),
                _SectionHeader('Car Information'),
                _InfoTile('${req.car.displayName} (${req.car.modelYear})', req.car.id),
                const HightSpacing(hight: 10),
                _SectionHeader('Service Dates'),
                _InfoTile('Coming Date', RentFormatters.shortDate(req.comingDate)),
                _InfoTile('Start Date', RentFormatters.shortDate(req.startDate)),
                _InfoTile('End Date', RentFormatters.shortDate(req.endDate)),
                const HightSpacing(hight: 10),
                _SectionHeader('Customer Information'),
                _InfoTile('Name', req.customerName),
                _InfoTile('Phone', req.customerPhone),
                _InfoTile('Location', req.location),
                const HightSpacing(hight: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

class _CompanyCarsTab extends StatelessWidget {
  final List<CompanyCarModel> cars;
  final RentController rent;

  const _CompanyCarsTab({required this.cars, required this.rent});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: EdgeInsets.all(16.r),
      itemCount: cars.length,
      itemBuilder: (context, index) {
        final car = cars[index];
        final history = rent.rentalsForCar(car.id);
        return InkWell(
          borderRadius: BorderRadius.circular(14.r),
          onTap: () => _showCarHistory(context, car, history),
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.all(14.r),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.greyE5E),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CarImageView(
                      car: car,
                      width: 72.w,
                      height: 60.h,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    const WidthSpacing(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${car.displayName} (${car.id})',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.blue101,
                            ),
                          ),
                          Text(
                            '${car.seatsCount} Seats • ${car.speedKmh.toInt()} km/h • ${car.rangeKmPerCharge.toInt()} km/charge',
                            style: TextStyle(
                              fontSize: 11.sp,
                              color: AppColors.grey4A5,
                            ),
                          ),
                          Text(
                            '${RentFormatters.currency(car.rentPricePerDay)}/day',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.green007,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const HightSpacing(hight: 10),
                const Divider(color: AppColors.greyE5E, height: 1),
                const HightSpacing(hight: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Rentals: ${history.length}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blue101,
                      ),
                    ),
                    Text(
                      'Problems: ${car.problems.length}',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color:
                            car.problems.isEmpty
                                ? AppColors.green007
                                : AppColors.orangeF54,
                      ),
                    ),
                    Text(
                      'View History →',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue144,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showCarHistory(
    BuildContext context,
    CompanyCarModel car,
    List<RentServiceModel> history,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder:
          (ctx) => DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.65,
            maxChildSize: 0.9,
            builder:
                (_, ctrl) => ListView(
                  controller: ctrl,
                  padding: EdgeInsets.all(20.r),
                  children: [
                    Text(
                      '${car.displayName} — ${car.id}',
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blue101,
                      ),
                    ),
                    const HightSpacing(hight: 14),
                    _SectionHeader('Rental History (${history.length})'),
                    if (history.isEmpty)
                      Text(
                        'No rentals recorded yet.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.grey6A7,
                        ),
                      )
                    else
                      ...history.map(
                        (r) => Padding(
                          padding: EdgeInsets.only(bottom: 8.h),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${r.id} • ${r.customerName} (${RentFormatters.shortDateNoYear(r.startDate)})',
                                  style: TextStyle(fontSize: 12.sp),
                                ),
                              ),
                              StatusBadge(status: r.status),
                            ],
                          ),
                        ),
                      ),
                    const HightSpacing(hight: 14),
                    _SectionHeader('Car Problems (${car.problems.length})'),
                    if (car.problems.isEmpty)
                      Text(
                        'No reported problems.',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.green007,
                        ),
                      )
                    else
                      ...car.problems.map(
                        (p) => Container(
                          margin: EdgeInsets.only(bottom: 6.h),
                          padding: EdgeInsets.all(10.r),
                          decoration: BoxDecoration(
                            color: AppColors.amberFEF,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            '• $p',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.blue101,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
          ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.greyE5E),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11.sp, color: AppColors.grey6A7),
          ),
          const HightSpacing(hight: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionBar extends StatelessWidget {
  final String label;
  final double pct;
  final Color color;

  const _DistributionBar({
    required this.label,
    required this.pct,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 12.sp)),
            Text(
              '${(pct * 100).round()}%',
              style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const HightSpacing(hight: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6.r),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8.h,
            backgroundColor: AppColors.greyF3F4,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.green007,
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final String label;
  final String value;
  const _InfoTile(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12.sp, color: AppColors.grey6A7)),
          const WidthSpacing(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.blue101,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
