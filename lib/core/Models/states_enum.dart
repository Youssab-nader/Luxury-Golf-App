import 'package:flutter/material.dart';

/// Legacy enum kept for compatibility with existing Fixing models.
enum ServStatus {
  disabled,
  pendingCustomerRequest,
  suspended,
  waitingEmployeeApproval,
  acceptedInProgress,
  working,
  completedSuccessfully,
  rejectedByEmployee,
  invoiceRequested,
}

/// Legacy enum kept for compatibility with existing screens.
enum RequestStatus {
  approved(statusName: 'Approved'),
  pinding(statusName: 'Pinding'),
  rejected(statusName: 'Rejected');

  final String statusName;

  const RequestStatus({required this.statusName});
}

/// Unified 5-state / 2-scenario lifecycle (+ customer cancellation)
/// used across Rent & Fix features and matched to the backend contract.
///
/// Scenarios:
/// - `pending` -> `rejected`
/// - `pending` -> `cancelled` (by customer before approval; no modification allowed)
/// - `pending` -> `approved` -> `inService` -> `completed`
enum ServiceRequestStatus {
  pending(
    apiValue: 'pending',
    label: 'Pending',
    backgroundColor: Color(0xffFEF3C7),
    textColor: Color(0xffB45309),
  ),
  approved(
    apiValue: 'approved',
    label: 'Approved',
    backgroundColor: Color(0xffDBEAFE),
    textColor: Color(0xff1447E6),
  ),
  inService(
    apiValue: 'in_service',
    label: 'In Service',
    backgroundColor: Color(0xffECFDF5),
    textColor: Color(0xff007A55),
  ),
  completed(
    apiValue: 'completed',
    label: 'Completed',
    backgroundColor: Color(0xffDCFCE7),
    textColor: Color(0xff008236),
  ),
  rejected(
    apiValue: 'rejected',
    label: 'Rejected',
    backgroundColor: Color(0xffFEE2E2),
    textColor: Color(0xffB91C1C),
  ),
  cancelled(
    apiValue: 'cancelled',
    label: 'Cancelled',
    backgroundColor: Color(0xffF3F4F6),
    textColor: Color(0xff4A5565),
  );

  final String apiValue;
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const ServiceRequestStatus({
    required this.apiValue,
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  bool get isActive =>
      this == pending || this == approved || this == inService;

  bool get isHistory =>
      this == completed || this == rejected || this == cancelled;

  static ServiceRequestStatus fromApi(String? value) {
    final normalized = (value ?? '').trim().toLowerCase();
    for (final status in values) {
      if (status.apiValue == normalized ||
          status.name.toLowerCase() == normalized ||
          status.label.toLowerCase() == normalized) {
        return status;
      }
    }
    if (normalized == 'canceled') return ServiceRequestStatus.cancelled;
    if (normalized == 'in progress' || normalized == 'in-service') {
      return ServiceRequestStatus.inService;
    }
    return ServiceRequestStatus.pending;
  }
}
