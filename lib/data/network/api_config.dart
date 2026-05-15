class ApiConfig {
  static const String baseUrl = 'https://calmiscious.hoocaitechnologies.com';
  // static const String baseUrl = 'https://84c5-59-145-191-140.ngrok-free.app';

  // Auth
  static const String sendOtp = '$baseUrl/api/auth/mobile/otp/send';
  static const String verifyOtp = '$baseUrl/api/auth/mobile/otp/verify';
  static const String login = '$baseUrl/api/auth/login';
  static const String register = '$baseUrl/api/auth/register';
  static const String googleLinkUrl = '$baseUrl/api/auth/google/link-url';
  static const String googleLogin = '$baseUrl/api/auth/google/login';
  static const String googleLink = '$baseUrl/api/auth/google/link';
  static const String profile = '$baseUrl/api/auth/profile';

  // Patient / Onboarding
  static const String patientGoals = '$baseUrl/api/patient/goals';
  static const String patientProfile = '$baseUrl/api/patient/profile';
  static const String doctors = '$baseUrl/api/user/doctors';

  // Courses
  static const String courses = '$baseUrl/api/courses';
  static String courseDetails(String id) => '$baseUrl/api/courses/$id';
  static String courseContent(String id) => '$baseUrl/api/courses/$id/content';

  // Books
  static const String books = '$baseUrl/api/books';
  static String bookDetails(String id) => '$baseUrl/api/books/$id';
  static String uploadBookContent(String id) => '$baseUrl/api/books/$id/upload';
  static String initPurchase(String id) => '$baseUrl/api/books/$id/purchase';
  static const String verifyBookPayment = '$baseUrl/api/books/verify';
  static const String myBooks = '$baseUrl/api/books/my/books';
  static String bookContent(String id) => '$baseUrl/api/books/$id/content';
  static String updateDelivery(String purchaseId) =>
      '$baseUrl/api/books/delivery/$purchaseId';

  // Doctor Auth
  static const String doctorSendOtp =
      '$baseUrl/api/doctor/auth/mobile/otp/send';
  static const String doctorVerifyOtp =
      '$baseUrl/api/doctor/auth/mobile/otp/verify';

  // Doctor Flow (Appointments & Sessions)
  static const String doctorAppointments =
      '$baseUrl/api/appointments/doctor/me';
  static String appointmentDetails(String id) =>
      '$baseUrl/api/appointments/$id';

  // Doctor Flow (Prescriptions & Transcriptions)
  static String transcriptions(String id) => '$baseUrl/api/transcriptions/$id';
  static String prescriptions(String id) => '$baseUrl/api/prescriptions/$id';
  static String finalizePrescription(String id) =>
      '$baseUrl/api/prescriptions/$id/finalize';
  static String restartPrescription(String id) =>
      '$baseUrl/api/prescriptions/$id/restart';

  // Slot Management
  static const String doctorFixtures = '$baseUrl/api/slots/doctor/me';
  static const String updateFixtures = '$baseUrl/api/slots/fixtures';
  static const String schedule = '$baseUrl/api/slots/schedule';
  static String toggleSchedule(String id) =>
      '$baseUrl/api/slots/schedule/$id/toggle';
  static const String slotOverride = '$baseUrl/api/slots/override';
  static String deleteOverride(String id) => '$baseUrl/api/slots/override/$id';
  static const String toggleManualBlock = '$baseUrl/api/slots/toggle-manual';

  // Financial Account
  static const String account = '$baseUrl/api/account';

  // Appointments (Patient & General)
  static const String pricing = '$baseUrl/api/config/pricing';
  static const String slots = '$baseUrl/api/slots';
  static const String appointments = '$baseUrl/api/appointments';
  static const String patientAppointments = '$baseUrl/api/appointments';
  static String confirmAppointment(String id) =>
      '$baseUrl/api/appointments/$id/confirm';
  static String cancelAppointment(String id) =>
      '$baseUrl/api/appointments/$id/cancel';
  static String appointmentReceipt(String id) =>
      '$baseUrl/api/appointments/$id/receipt';

  // Live Streaming
  static const String startLive = '$baseUrl/api/live/start';
  static const String activeLives = '$baseUrl/api/live/active';
  static String joinLive(String id) => '$baseUrl/api/live/$id/join';
  static String liveDetails(String id) => '$baseUrl/api/live/$id';
  static String endLive(String id) => '$baseUrl/api/live/$id/end';

  // Course Management (Doctor)
  static const String createCourse = '$baseUrl/api/courses';
  static String createSection(String courseId) =>
      '$baseUrl/api/courses/$courseId/sections';
  static String addLecture(String courseId, String sectionId) =>
      '$baseUrl/api/courses/$courseId/$sectionId/lectures';
  static const String myCourses = '$baseUrl/api/courses/my/courses';

  // Music Module
  static const String music = '$baseUrl/api/music';
  static String musicDetails(String id) => '$baseUrl/api/music/$id';
  static const String mySharedMusic = '$baseUrl/api/music/my/shared';

  // Journal Module
  static const String journals = '$baseUrl/api/journals';
  static String journalDetails(String id) => '$baseUrl/api/journals/$id';
  static const String journalStreak = '$baseUrl/api/journals/streak';
  static const String journalLogs = '$baseUrl/api/journals/logs';

  // E-commerce - Categories
  static const String categories = '$baseUrl/api/ecommerce/categories';

  // E-commerce - Products
  static const String products = '$baseUrl/api/ecommerce/products';
  static String productDetails(String id) =>
      '$baseUrl/api/ecommerce/products/$id';

  // E-commerce - Cart (Cloud-Synced)
  static const String cart = '$baseUrl/api/ecommerce/cart';
  static const String cartAdd = '$baseUrl/api/ecommerce/cart/add';
  static const String cartUpdate = '$baseUrl/api/ecommerce/cart/update';
  static const String cartRemove = '$baseUrl/api/ecommerce/cart/remove';
  static const String cartClear = '$baseUrl/api/ecommerce/cart/clear';

  // E-commerce - Orders
  static const String orders = '$baseUrl/api/ecommerce/orders';
  static const String myOrders = '$baseUrl/api/ecommerce/orders/my';
  static String cancelOrder(String id) =>
      '$baseUrl/api/ecommerce/orders/$id/cancel';
  static String orderReceipt(String id) =>
      '$baseUrl/api/ecommerce/orders/$id/receipt';
  static String initiateRefund(String id) =>
      '$baseUrl/api/ecommerce/orders/$id/initiate-refund';

  // E-commerce - Returns
  static String createReturn(String orderId) =>
      '$baseUrl/api/ecommerce/returns/$orderId';

  // E-commerce - Reviews
  static const String reviews = '$baseUrl/api/ecommerce/reviews';
  static String productReviews(String productId) =>
      '$baseUrl/api/ecommerce/reviews/$productId';
  static String checkReview(String productId) =>
      '$baseUrl/api/ecommerce/reviews/check/$productId';
  static String markReviewHelpful(String id) =>
      '$baseUrl/api/ecommerce/reviews/$id/helpful';

  // E-commerce - Revenue
  static const String revenue = '$baseUrl/api/revenue';
}
