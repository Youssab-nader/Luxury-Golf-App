import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Components/screen_header_widget.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

class AdminRentRequestsScreen extends StatefulWidget {
  const AdminRentRequestsScreen({super.key});

  @override
  State<AdminRentRequestsScreen> createState() =>
      _AdminRentRequestsScreenState();
}

class _AdminRentRequestsScreenState extends State<AdminRentRequestsScreen> {
  final _searchCtrl = TextEditingController();
  ServiceRequestStatus? _statusFilter;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final analytics = rent.analytics;
    final filtered = rent.filterRequests(
      status: _statusFilter,
      searchQuery: _searchCtrl.text,
    );

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.blue155,
        foregroundColor: AppColors.white,
        onPressed: () => context.pushNamed(AppRouts.adminCreateRent),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New for Customer'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeaderWidget(
              mainText: 'Rental Requests',
              subText: 'Manage customer rent service requests',
              color: AppColors.blue155,
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
              child: TextField(
                controller: _searchCtrl,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search by name, RNT ID, or cart ID...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon:
                      _searchCtrl.text.isNotEmpty
                          ? IconButton(
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                          : null,
                  filled: true,
                  fillColor: AppColors.greyF3F4,
                  contentPadding: EdgeInsets.symmetric(vertical: 10.h),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            if (analytics != null)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                child: Row(
                  children: [
                    _KpiChip(
                      label: 'Total',
                      count: analytics.totalBookings,
                      selected: _statusFilter == null,
                      color: AppColors.blue155,
                      onTap: () => setState(() => _statusFilter = null),
                    ),
                    _KpiChip(
                      label: 'Pending',
                      count: analytics.pendingCount,
                      selected: _statusFilter == ServiceRequestStatus.pending,
                      color: AppColors.amberD97,
                      onTap:
                          () => setState(
                            () => _statusFilter = ServiceRequestStatus.pending,
                          ),
                    ),
                    _KpiChip(
                      label: 'Approved',
                      count: analytics.approvedCount,
                      selected: _statusFilter == ServiceRequestStatus.approved,
                      color: AppColors.blue144,
                      onTap:
                          () => setState(
                            () => _statusFilter = ServiceRequestStatus.approved,
                          ),
                    ),
                    _KpiChip(
                      label: 'In Service',
                      count: analytics.inServiceCount,
                      selected: _statusFilter == ServiceRequestStatus.inService,
                      color: AppColors.green007,
                      onTap:
                          () => setState(
                            () =>
                                _statusFilter = ServiceRequestStatus.inService,
                          ),
                    ),
                    _KpiChip(
                      label: 'Completed',
                      count: analytics.completedCount,
                      selected: _statusFilter == ServiceRequestStatus.completed,
                      color: AppColors.green008,
                      onTap:
                          () => setState(
                            () =>
                                _statusFilter = ServiceRequestStatus.completed,
                          ),
                    ),
                    _KpiChip(
                      label: 'Cancelled',
                      count: analytics.cancelledCount,
                      selected: _statusFilter == ServiceRequestStatus.cancelled,
                      color: AppColors.grey4A5,
                      onTap:
                          () => setState(
                            () =>
                                _statusFilter = ServiceRequestStatus.cancelled,
                          ),
                    ),
                    _KpiChip(
                      label: 'Rejected',
                      count: analytics.rejectedCount,
                      selected: _statusFilter == ServiceRequestStatus.rejected,
                      color: AppColors.redB91,
                      onTap:
                          () => setState(
                            () => _statusFilter = ServiceRequestStatus.rejected,
                          ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child:
                  filtered.isEmpty
                      ? const RentEmptyState(
                        icon: Icons.inbox_outlined,
                        title: 'No matching rental requests',
                        subtitle: 'Try changing the status filter or search.',
                      )
                      : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 90.h),
                        itemCount: filtered.length,
                        itemBuilder:
                            (context, index) => _AdminRentRequestCard(
                              request: filtered[index],
                              onView:
                                  () => _openDetailsSheet(
                                    context,
                                    rent,
                                    filtered[index],
                                  ),
                              onApprove:
                                  () => _changeStatus(
                                    context,
                                    rent,
                                    filtered[index].id,
                                    ServiceRequestStatus.approved,
                                  ),
                              onReject:
                                  () => _rejectWithReason(
                                    context,
                                    rent,
                                    filtered[index].id,
                                  ),
                              onStart:
                                  () => _changeStatus(
                                    context,
                                    rent,
                                    filtered[index].id,
                                    ServiceRequestStatus.inService,
                                  ),
                              onComplete:
                                  () => _changeStatus(
                                    context,
                                    rent,
                                    filtered[index].id,
                                    ServiceRequestStatus.completed,
                                  ),
                            ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeStatus(
    BuildContext context,
    RentController rent,
    String requestId,
    ServiceRequestStatus newStatus,
  ) async {
    await rent.updateStatus(requestId: requestId, status: newStatus);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$requestId marked as ${newStatus.label}')),
      );
    }
  }

  Future<void> _rejectWithReason(
    BuildContext context,
    RentController rent,
    String requestId,
  ) async {
    final reasonCtrl = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Reject $requestId'),
            content: TextField(
              controller: reasonCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Reason for rejection (optional)...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.redE70,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Reject'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      await rent.updateStatus(
        requestId: requestId,
        status: ServiceRequestStatus.rejected,
        rejectionReason:
            reasonCtrl.text.trim().isEmpty ? null : reasonCtrl.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$requestId rejected')),
        );
      }
    }
  }

  void _openDetailsSheet(
    BuildContext context,
    RentController rent,
    RentServiceModel req,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22.r)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          maxChildSize: 0.92,
          minChildSize: 0.45,
          builder: (_, scrollCtrl) {
            return ListView(
              controller: scrollCtrl,
              padding: EdgeInsets.all(20.r),
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.greyD1D,
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                ),
                const HightSpacing(hight: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Request Details',
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w800,
                        color: AppColors.blue101,
                      ),
                    ),
                    StatusBadge(status: req.status),
                  ],
                ),
                const HightSpacing(hight: 14),
                _DetailRow('Request ID', req.id),
                _DetailRow('Confirmation Code', req.confirmationCode),
                _DetailRow('Customer Name', req.customerName),
                _DetailRow('Phone', req.customerPhone),
                _DetailRow('Location', req.location),
                _DetailRow(
                  'Cart',
                  '${req.car.displayName} (${req.car.id})',
                ),
                _DetailRow(
                  'Coming Date',
                  RentFormatters.shortDate(req.comingDate),
                ),
                _DetailRow(
                  'Start - End',
                  '${RentFormatters.shortDate(req.startDate)} → ${RentFormatters.shortDate(req.endDate)}',
                ),
                _DetailRow('Duration', '${req.totalDays} days'),
                _DetailRow('Pickup Time', req.pickupTime),
                _DetailRow('Payment', req.paymentMethod),
                _DetailRow('Total Cost', RentFormatters.currency(req.totalCost)),
                if (req.createdBySupport)
                  _DetailRow('Source', 'Created by Customer Support'),
                if (req.notes != null && req.notes!.isNotEmpty)
                  _DetailRow('Notes', req.notes!),
                if (req.rejectionReason != null &&
                    req.rejectionReason!.isNotEmpty)
                  _DetailRow('Rejection Reason', req.rejectionReason!),
                if (req.userRating != null)
                  _DetailRow(
                    'Customer Rating',
                    '${req.userRating!.toStringAsFixed(1)} / 5 ${req.userReviewComment != null ? '— "${req.userReviewComment}"' : ''}',
                  ),
                if (req.problemReports.isNotEmpty) ...[
                  const HightSpacing(hight: 10),
                  Text(
                    'Reported Problems (${req.problemReports.length})',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.orangeF54,
                    ),
                  ),
                  const HightSpacing(hight: 6),
                  ...req.problemReports.map(
                    (p) => Container(
                      margin: EdgeInsets.only(bottom: 6.h),
                      padding: EdgeInsets.all(10.r),
                      decoration: BoxDecoration(
                        color: AppColors.amberFEF,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Text(
                        '${p.id}: ${p.description}',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.blue101,
                        ),
                      ),
                    ),
                  ),
                ],
                const HightSpacing(hight: 18),
                if (req.status == ServiceRequestStatus.pending)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.redE70,
                            side: const BorderSide(color: AppColors.redE70),
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _rejectWithReason(context, rent, req.id);
                          },
                          child: const Text('Reject'),
                        ),
                      ),
                      const WidthSpacing(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.green00A,
                            foregroundColor: AppColors.white,
                          ),
                          onPressed: () {
                            Navigator.pop(ctx);
                            _changeStatus(
                              context,
                              rent,
                              req.id,
                              ServiceRequestStatus.approved,
                            );
                          },
                          child: const Text('Approve'),
                        ),
                      ),
                    ],
                  )
                else if (req.status == ServiceRequestStatus.approved)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.blue155,
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _changeStatus(
                        context,
                        rent,
                        req.id,
                        ServiceRequestStatus.inService,
                      );
                    },
                    child: const Text('Start Rental (In Service)'),
                  )
                else if (req.status == ServiceRequestStatus.inService)
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green008,
                      foregroundColor: AppColors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _changeStatus(
                        context,
                        rent,
                        req.id,
                        ServiceRequestStatus.completed,
                      );
                    },
                    child: const Text('Mark Completed'),
                  )
                else
                  OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Close'),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _AdminRentRequestCard extends StatelessWidget {
  final RentServiceModel request;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onStart;
  final VoidCallback onComplete;

  const _AdminRentRequestCard({
    required this.request,
    required this.onView,
    required this.onApprove,
    required this.onReject,
    required this.onStart,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.greyE5E),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          request.id,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w800,
                            color: AppColors.blue0026,
                          ),
                        ),
                        if (request.createdBySupport) ...[
                          const WidthSpacing(width: 6),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 6.w,
                              vertical: 2.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.blueEEF,
                              borderRadius: BorderRadius.circular(6.r),
                            ),
                            child: Text(
                              'Support',
                              style: TextStyle(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.blue144,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      request.customerName,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.blue101,
                      ),
                    ),
                  ],
                ),
              ),
              StatusBadge(status: request.status),
            ],
          ),
          const HightSpacing(hight: 8),
          Text(
            'Cart: ${request.car.id} • ${request.car.displayName}',
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey364),
          ),
          Text(
            '${RentFormatters.shortDate(request.startDate)} • ${request.pickupTime} • ${request.totalDays} days',
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey4A5),
          ),
          Text(
            request.location,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey6A7),
          ),
          if (request.problemReports.isNotEmpty) ...[
            const HightSpacing(hight: 6),
            Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  size: 15.r,
                  color: AppColors.orangeF54,
                ),
                const WidthSpacing(width: 4),
                Text(
                  '${request.problemReports.length} customer issue report(s)',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.orangeF54,
                  ),
                ),
              ],
            ),
          ],
          const HightSpacing(hight: 10),
          const Divider(color: AppColors.greyE5E, height: 1),
          const HightSpacing(hight: 8),
          Row(
            children: [
              Text(
                RentFormatters.currency(request.totalCost),
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue144,
                ),
              ),
              const Spacer(),
              TextButton(onPressed: onView, child: const Text('View')),
              if (request.status == ServiceRequestStatus.pending) ...[
                TextButton(
                  onPressed: onReject,
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.redE70,
                  ),
                  child: const Text('Reject'),
                ),
                ElevatedButton(
                  onPressed: onApprove,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green00A,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                  ),
                  child: const Text('Approve'),
                ),
              ] else if (request.status == ServiceRequestStatus.approved)
                ElevatedButton(
                  onPressed: onStart,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.blue155,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                  ),
                  child: const Text('Start'),
                )
              else if (request.status == ServiceRequestStatus.inService)
                ElevatedButton(
                  onPressed: onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green008,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(horizontal: 12.w),
                  ),
                  child: const Text('Complete'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KpiChip extends StatelessWidget {
  final String label;
  final int count;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _KpiChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 8.w),
      child: InkWell(
        borderRadius: BorderRadius.circular(10.r),
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: selected ? color : AppColors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: selected ? color : AppColors.greyE5E),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.white : AppColors.grey364,
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120.w,
            child: Text(
              label,
              style: TextStyle(fontSize: 12.sp, color: AppColors.grey6A7),
            ),
          ),
          Expanded(
            child: Text(
              value,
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
