import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:luxury_golf_app/Features/Auth/Controllers/auth_controller.dart';
import 'package:luxury_golf_app/core/Widgets/spacing_widget.dart';
import 'package:luxury_golf_app/core/routing/app_routs.dart';
import 'package:luxury_golf_app/core/styles/app_colors.dart';
import 'package:provider/provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final session = auth.session;

    return SingleChildScrollView(
      padding: EdgeInsets.all(20.r),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile',
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.w800,
              color: AppColors.blue101,
            ),
          ),
          const HightSpacing(hight: 20),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(18.r),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.greyE5E),
            ),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36.r,
                  backgroundColor: AppColors.blueE7F,
                  backgroundImage:
                      (session?.photoUrl != null &&
                              session!.photoUrl!.trim().isNotEmpty)
                          ? NetworkImage(session.photoUrl!)
                          : null,
                  child:
                      (session?.photoUrl == null ||
                              session!.photoUrl!.trim().isEmpty)
                          ? Icon(
                            Icons.person_rounded,
                            size: 36.r,
                            color: AppColors.blue144,
                          )
                          : null,
                ),
                const HightSpacing(hight: 12),
                Text(
                  session?.name.isNotEmpty == true ? session!.name : 'Customer',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blue101,
                  ),
                ),
                if (session?.email.isNotEmpty == true) ...[
                  const HightSpacing(hight: 4),
                  Text(
                    session!.email,
                    style: TextStyle(fontSize: 13.sp, color: AppColors.grey6A7),
                  ),
                ],
                if (session?.phone != null &&
                    session!.phone!.trim().isNotEmpty) ...[
                  const HightSpacing(hight: 4),
                  Text(
                    session.phone!,
                    style: TextStyle(fontSize: 13.sp, color: AppColors.grey4A5),
                  ),
                ],
              ],
            ),
          ),
          const HightSpacing(hight: 24),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () async {
                await context.read<AuthController>().logout();
                if (!context.mounted) return;
                context.goNamed(AppRouts.login);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.redE70,
                side: const BorderSide(color: AppColors.redE70),
                minimumSize: Size(double.infinity, 48.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
            ),
          ),
        ],
      ),
    );
  }
}
