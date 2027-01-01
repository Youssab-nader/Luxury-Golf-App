/// Endpoint paths matching the Luxury Golf Car OpenAPI 3.1.0 spec (Apidog).
class ApiEndpoints {
  // Auth
  static const String googleSignup = '/user/auth/google';
  static const String employeeLogin = '/employee/login';
  static const String employeeSignup = '/employee/signup';
  static const String logout = '/logout';

  // Users & Employees
  static const String user = '/user';
  static String userById(String id) => '/user/$id';
  static const String employee = '/employee';
  static const String allEmployees = '/employee/all';
  static String employeeById(String id) => '/employee/$id';

  // Permissions
  static const String permissions = '/permission';
  static String permissionById(String id) => '/permission/$id';

  // Cars
  static const String cars = '/car';
  static String carById(String id) => '/car/$id';

  // Rents
  static const String rents = '/rent';
  static String rentById(String id) => '/rent/$id';

  // Feedbacks
  static const String feedbacks = '/feedback';
  static String feedbackById(String id) => '/feedback/$id';

  // User Devices (Notifications)
  static const String userDevices = '/userDevices';

  // Images
  static const String images = '/image';
  static String imageById(String id) => '/image/$id';
}
