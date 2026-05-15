import 'package:get/get.dart';
import '../res/routes/routes_name.dart';

class RoleSelectionController extends GetxController {
  late String mobile;
  late String onboardingFlow;

  @override
  void onInit() {
    super.onInit();
    mobile = Get.arguments?['mobile'] ?? '';
    onboardingFlow = Get.arguments?['onboardingFlow'] ?? 'HOME';
  }

  void selectUser() {
    Get.toNamed(RouteName.loginScreen);
  }

  void selectDoctor() {
    Get.toNamed(RouteName.doctorLoginScreen);
  }
}
