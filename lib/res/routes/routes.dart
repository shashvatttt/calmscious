import 'package:calmscious/view/main/main_screen.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';

import '../../view/auth/auth_screen.dart';
import '../../view/auth/login_screen.dart';
import '../../view/auth/otp_screen.dart';
import '../../view/auth/role_selection_screen.dart';
import '../../view/doctor/dashboard_screen.dart';
import '../../view/doctor/client_details_screen.dart';
import '../../view/doctor/session_details_screen.dart';
import '../../view/doctor/session_prescription_screen.dart';
import '../../view/doctor/session_transcription_screen.dart';
import '../../view/doctor/coach_details_screen.dart';
import '../../view/doctor/coach_profile_screen.dart';
import '../../view/doctor/doctor_login_screen.dart';
import '../../view/doctor/doctor_otp_screen.dart';
import '../../view/doctor/doctor_slot_screen.dart';
import '../../view/explore/course_details_screen.dart';
import '../../view/explore/all_courses_screen.dart';
import '../../view/explore/add_books_screen.dart';
import '../../view/checkout/payment_method_screen.dart';
import '../../view/checkout/review_summary_screen.dart';
import '../../view/checkout/payment_success_screen.dart';
import '../../view/checkout/e_receipt_screen.dart';
import '../../view/home/live_sessions_screen.dart';
import '../../view/home/select_service_screen.dart';
import '../../view/home/book_session_screen.dart';
import '../../view/home/doctor_selection_screen.dart';
import '../../view/profile/prescription_screen.dart';
import '../../view/profile/patient_appointments_screen.dart';
import '../../view/explore/product_details_screen.dart';
import '../../view/explore/cart_screen.dart';
import '../../view/explore/checkout_shop_screen.dart';
import '../../view/explore/product_reviews_screen.dart';
import '../../view/explore/order_history_screen.dart';
import '../../view/explore/rate_gift_screen.dart';
import '../../view/explore/return_gift_screen.dart';
import '../../view/explore/filters_screen.dart';
import '../../view/onboarding/goal_selection_screen.dart';
import '../../view/onboarding/profile_setup_screen.dart';
import '../../view/onboarding/onboarding_screen.dart';
import '../../view/splash/splash_screen.dart';
import '../../view/home/vibrational_archive_screen.dart';
import '../../view/home/journal_dashboard_screen.dart';
import '../../view/home/add_journal_screen.dart';
import '../../view/doctor/doctor_sessions_screen.dart';
import '../../view/doctor/approval_pending_screen.dart';
import 'routes_name.dart';

class AppRoutes {
  static appRoutes() => [
    GetPage(
      name: RouteName.splashScreen,
      page: () => const SplashScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.onboardingScreen,
      page: () => const OnboardingScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.authScreen,
      page: () => const AuthScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.loginScreen,
      page: () => const LoginScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.otpScreen,
      page: () => const OtpScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.roleSelectionScreen,
      page: () => const RoleSelectionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorDashboardScreen,
      page: () => const DoctorDashboardScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorLoginScreen,
      page: () => const DoctorLoginScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorOtpScreen,
      page: () => const DoctorOtpScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.clientDetailsScreen,
      page: () => const ClientDetailsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.sessionDetailsScreen,
      page: () => const SessionDetailsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.sessionPrescriptionScreen,
      page: () => const SessionPrescriptionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.sessionTranscriptionScreen,
      page: () => const SessionTranscriptionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.coachDetailsScreen,
      page: () => const CoachDetailsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.coachProfileScreen,
      page: () => const CoachProfileScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.courseDetailsScreen,
      page: () => const CourseDetailsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.goalSelectionScreen,
      page: () => const GoalSelectionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.profileSetupScreen,
      page: () => const ProfileSetupScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.allCoursesScreen,
      page: () => const AllCoursesScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.filtersScreen,
      page: () => const FiltersScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.addBooksScreen,
      page: () => const AddBooksScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.paymentMethodScreen,
      page: () => const PaymentMethodScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.reviewSummaryScreen,
      page: () => const ReviewSummaryScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.paymentSuccessScreen,
      page: () => const PaymentSuccessScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: RouteName.eReceiptScreen,
      page: () => const EReceiptScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: RouteName.liveSessionsScreen,
      page: () => const LiveSessionsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.selectServiceScreen,
      page: () => const SelectServiceScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorSelectionScreen,
      page: () => const DoctorSelectionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.bookSessionScreen,
      page: () => const BookSessionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.prescriptionScreen,
      page: () => const PrescriptionScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.productDetailsScreen,
      page: () => const ProductDetailsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.cartShopScreen,
      page: () => const CartScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.checkoutShopScreen,
      page: () => const CheckoutShopScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.productReviewsScreen,
      page: () => const ProductReviewsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.orderHistoryScreen,
      page: () => const OrderHistoryScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.rateGiftScreen,
      page: () => const RateGiftScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.returnGiftScreen,
      page: () => const ReturnGiftScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.homeScreen,
      page: () => MainScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: RouteName.patientAppointmentsScreen,
      page: () => const PatientAppointmentsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorSlotScreen,
      page: () => const DoctorSlotScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.vibrationalArchiveScreen,
      page: () => const VibrationalArchiveScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.journalDashboardScreen,
      page: () => const JournalDashboardScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.addJournalScreen,
      page: () => const AddJournalScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.doctorSessionsScreen,
      page: () => const DoctorSessionsScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: RouteName.approvalPendingScreen,
      page: () => const ApprovalPendingScreen(),
      transitionDuration: const Duration(milliseconds: 250),
      transition: Transition.fadeIn,
    ),
  ];
}
