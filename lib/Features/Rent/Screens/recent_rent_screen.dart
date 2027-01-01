import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:luxury_golf_app/Features/Rent/Controllers/rent_controller.dart';
import 'package:luxury_golf_app/Features/Rent/Models/rent_service_model.dart';
import 'package:luxury_golf_app/Features/Rent/Widgets/rent_shared_widgets.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:luxury_golf_app/core/styles/app_fonts.dart';
import 'package:luxury_golf_app/core/styles/app_styles.dart';
import 'package:provider/provider.dart';

class RecentRentScreen extends StatelessWidget {
  const RecentRentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final rent = context.watch<RentController>();
    final items = rent.historyUserRequests;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Rental History',
          style: AppTextStyles.blue101w400s16.copyWith(
            fontFamily: AppFonts.secondFont,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body:
          items.isEmpty
              ? const RentEmptyState(
                icon: Icons.history_rounded,
                title: 'No past rentals yet',
                subtitle:
                    'Completed, rejected, and cancelled rentals will appear here.',
              )
              : ListView.builder(
                padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                itemCount: items.length,
                itemBuilder:
                    (context, index) => _HistoryRentCard(
                      request: items[index],
                      onRate: () => _showRatingDialog(context, rent, items[index]),
                    ),
              ),
    );
  }

  Future<void> _showRatingDialog(
    BuildContext context,
    RentController rent,
    RentServiceModel req,
  ) async {
    double rating = 5;
    final commentCtrl = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => StatefulBuilder(
            builder:
                (ctx, setDialogState) => AlertDialog(
                  title: Text('Rate Rental ${req.id}'),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'How was your experience with ${req.car.displayName}?',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.grey4A5,
                        ),
                      ),
                      const HightSpacing(hight: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          final starVal = i + 1;
                          return IconButton(
                            onPressed: () {
                              setDialogState(() => rating = starVal.toDouble());
                            },
                            icon: Icon(
                              starVal <= rating
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              color: AppColors.amberD97,
                              size: 30.r,
                            ),
                          );
                        }),
                      ),
                      const HightSpacing(hight: 10),
                      TextField(
                        controller: commentCtrl,
                        maxLines: 3,
                        decoration: InputDecoration(
                          hintText: 'Share a quick review (optional)...',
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
                      child: const Text('Later'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.blue144,
                        foregroundColor: AppColors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Submit Rating'),
                    ),
                  ],
                ),
          ),
    );

    if (submitted == true) {
      await rent.rateService(
        requestId: req.id,
        rating: rating,
        comment:
            commentCtrl.text.trim().isEmpty ? null : commentCtrl.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thanks for rating your rental!')),
        );
      }
    }
  }
}

class _HistoryRentCard extends StatelessWidget {
  final RentServiceModel request;
  final VoidCallback onRate;

  const _HistoryRentCard({required this.request, required this.onRate});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.all(15.r),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.greyE5E),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                request.id,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: AppColors.blue0026,
                ),
              ),
              StatusBadge(status: request.status),
            ],
          ),
          const HightSpacing(hight: 8),
          Text(
            '${request.car.displayName} (${request.car.id})',
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
              color: AppColors.blue101,
            ),
          ),
          const HightSpacing(hight: 4),
          Text(
            '${RentFormatters.shortDate(request.startDate)} - ${RentFormatters.shortDate(request.endDate)} • ${request.totalDays} days',
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey4A5),
          ),
          Text(
            request.location,
            style: TextStyle(fontSize: 12.sp, color: AppColors.grey6A7),
          ),
          if (request.rejectionReason != null &&
              request.rejectionReason!.trim().isNotEmpty) ...[
            const HightSpacing(hight: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                color: AppColors.redFEE,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'Reason: ${request.rejectionReason}',
                style: TextStyle(fontSize: 12.sp, color: AppColors.redB91),
              ),
            ),
          ],
          const HightSpacing(hight: 10),
          const Divider(color: AppColors.greyE5E, height: 1),
          const HightSpacing(hight: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                RentFormatters.currency(request.totalCost),
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.blue0026,
                ),
              ),
              if (request.userRating != null)
                Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 18.r,
                      color: AppColors.amberD97,
                    ),
                    const WidthSpacing(width: 4),
                    Text(
                      request.userRating!.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.blue101,
                      ),
                    ),
                  ],
                )
              else if (request.canRate)
                ElevatedButton.icon(
                  onPressed: onRate,
                  icon: Icon(Icons.star_outline_rounded, size: 16.r),
                  label: const Text('Rate Rental'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amberD97,
                    foregroundColor: AppColors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
            ],
          ),
          if (request.userReviewComment != null &&
              request.userReviewComment!.trim().isNotEmpty) ...[
            const HightSpacing(hight: 6),
            Text(
              '"${request.userReviewComment}"',
              style: TextStyle(
                fontSize: 12.sp,
                fontStyle: FontStyle.italic,
                color: AppColors.grey4A5,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
