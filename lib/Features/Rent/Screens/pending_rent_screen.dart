import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Models/states_enum.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_fonts.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class PendingRentScreen extends StatefulWidget {
  const PendingRentScreen({super.key});

  @override
  State<PendingRentScreen> createState() => _PendingRentScreenState();
}

class _PendingRentScreenState extends State<PendingRentScreen> {
  ServiceRequestStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final activeAll = rent.activeUserRequests;
    final items =
        _filter == null
            ? activeAll
            : activeAll.where((r) => r.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Active & Pending Rentals',
          style: AppTextStyles.blue101w400s16.copyWith(
            fontFamily: AppFonts.secondFont,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Rental History',
            onPressed: () => context.pushNamed(AppRouts.rentHistory),
            icon: const Icon(Icons.history_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 12.h),
            child: Row(
              children: [
                _FilterChip(
                  label: 'All (${activeAll.length})',
                  selected: _filter == null,
                  onTap: () => setState(() => _filter = null),
                ),
                const WidthSpacing(width: 8),
                _FilterChip(
                  label:
                      'Pending (${activeAll.where((r) => r.status == ServiceRequestStatus.pending).length})',
                  selected: _filter == ServiceRequestStatus.pending,
                  onTap:
                      () => setState(
                        () => _filter = ServiceRequestStatus.pending,
                      ),
                ),
                const WidthSpacing(width: 8),
                _FilterChip(
                  label:
                      'Approved (${activeAll.where((r) => r.status == ServiceRequestStatus.approved).length})',
                  selected: _filter == ServiceRequestStatus.approved,
                  onTap:
                      () => setState(
                        () => _filter = ServiceRequestStatus.approved,
                      ),
                ),
                const WidthSpacing(width: 8),
                _FilterChip(
                  label:
                      'In Service (${activeAll.where((r) => r.status == ServiceRequestStatus.inService).length})',
                  selected: _filter == ServiceRequestStatus.inService,
                  onTap:
                      () => setState(
                        () => _filter = ServiceRequestStatus.inService,
                      ),
                ),
              ],
            ),
          ),
          Expanded(
            child:
                items.isEmpty
                    ? RentEmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'No active rentals',
                      subtitle:
                          'Book a golf cart and track approval, remaining days, and status right here.',
                      actionLabel: 'Rent a Cart',
                      onAction:
                          () => context.pushNamed(AppRouts.rentingDateScreen),
                    )
                    : ListView.builder(
                      padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                      itemCount: items.length,
                      itemBuilder:
                          (context, index) => _ActiveRentCard(
                            request: items[index],
                            onCancel: () => _confirmCancel(context, rent, items[index]),
                            onReport: () => _showReportDialog(context, rent, items[index]),
                          ),
                    ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    RentController rent,
    RentServiceModel req,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: const Text('Cancel Rental Request?'),
            content: Text(
              'Request ${req.id} will be cancelled. Note: submitted requests cannot be modified, only cancelled.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Keep'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.redE70,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Cancel Request'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      await rent.cancelRequest(req.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rental ${req.id} cancelled')),
        );
      }
    }
  }

  Future<void> _showReportDialog(
    BuildContext context,
    RentController rent,
    RentServiceModel req,
  ) async {
    final controller = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            title: Text('Report Issue — ${req.id}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Describe the problem with your rented golf cart so our team can assist right away.',
                  style: TextStyle(fontSize: 13.sp, color: AppColors.grey4A5),
                ),
                const HightSpacing(hight: 12),
                TextField(
                  controller: controller,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'e.g. Battery draining quickly, tire issue...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Close'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orangeF54,
                  foregroundColor: AppColors.white,
                ),
                onPressed: () {
                  if (controller.text.trim().isEmpty) return;
                  Navigator.pop(ctx, true);
                },
                child: const Text('Send Report'),
              ),
            ],
          ),
    );
    if (submitted == true && controller.text.trim().isNotEmpty) {
      await rent.reportProblem(
        requestId: req.id,
        description: controller.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Problem report sent to support')),
        );
      }
    }
  }
}

class _ActiveRentCard extends StatelessWidget {
  final RentServiceModel request;
  final VoidCallback onCancel;
  final VoidCallback onReport;

  const _ActiveRentCard({
    required this.request,
    required this.onCancel,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(15.r),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header uses Rental Service ID (TODO #7)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    request.id,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: AppColors.blue0026,
                    ),
                  ),
                  Text(
                    'Code: ${request.confirmationCode}',
                    style: TextStyle(fontSize: 11.sp, color: AppColors.grey6A7),
                  ),
                ],
              ),
              StatusBadge(status: request.status),
            ],
          ),
          const HightSpacing(hight: 12),
          RentLifecycleStepper(status: request.status),
          const HightSpacing(hight: 12),
          const Divider(color: AppColors.greyE5E, height: 1),
          const HightSpacing(hight: 10),
          Row(
            children: [
              CarImageView(
                car: request.car,
                width: 68.w,
                height: 58.h,
                borderRadius: BorderRadius.circular(10.r),
              ),
              const WidthSpacing(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.car.displayName,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue101,
                      ),
                    ),
                    Text(
                      '${RentFormatters.shortDateNoYear(request.startDate)} - ${RentFormatters.shortDateNoYear(request.endDate)} • ${request.totalDays} days',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.grey4A5,
                      ),
                    ),
                    Text(
                      request.location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.grey6A7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Remaining days countdown banner for Approved / In-Service (TODO #8)
          if (request.status == ServiceRequestStatus.inService ||
              request.status == ServiceRequestStatus.approved) ...[
            const HightSpacing(hight: 12),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: AppColors.greenECF,
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: AppColors.greenB9F),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.timer_outlined,
                    size: 18.r,
                    color: AppColors.green007,
                  ),
                  const WidthSpacing(width: 8),
                  Text(
                    request.status == ServiceRequestStatus.inService
                        ? '${request.remainingDays} ${request.remainingDays == 1 ? 'day' : 'days'} remaining in your rental'
                        : 'Ready! Pickup at ${request.pickupTime} • ${request.remainingDays} days left',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.green007,
                    ),
                  ),
                ],
              ),
            ),
          ],

          if (request.problemReports.isNotEmpty) ...[
            const HightSpacing(hight: 10),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: AppColors.amberFEF,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Reported Problems (${request.problemReports.length})',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.amberD97,
                    ),
                  ),
                  ...request.problemReports.map(
                    (p) => Padding(
                      padding: EdgeInsets.only(top: 3.h),
                      child: Text(
                        '• ${p.description}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.blue101,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const HightSpacing(hight: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                RentFormatters.currency(request.totalCost),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue0026,
                ),
              ),
              Row(
                children: [
                  // TODO #6: Cancel only (no Modify button)
                  if (request.canCancel)
                    OutlinedButton(
                      onPressed: onCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.redE70,
                        side: const BorderSide(color: AppColors.redE70),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  // TODO #8: Report Problem during active rental
                  if (request.canReportProblem) ...[
                    const WidthSpacing(width: 8),
                    ElevatedButton.icon(
                      onPressed: onReport,
                      icon: Icon(Icons.report_problem_outlined, size: 16.r),
                      label: const Text('Report Issue'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.orangeF54,
                        foregroundColor: AppColors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(999.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.blue144 : AppColors.greyF3F4,
          borderRadius: BorderRadius.circular(999.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: FontWeight.w600,
            color: selected ? AppColors.white : AppColors.grey4A5,
          ),
        ),
      ),
    );
  }
}
