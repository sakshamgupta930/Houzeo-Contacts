import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import '../../../data/repositories/contact_repository.dart';
import '../../../data/repositories/hybrid_repository.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    if (!Get.isRegistered<ContactRepository>()) {
      Get.lazyPut<ContactRepository>(() => HybridContactRepository());
    }
    Get.lazyPut<HomeController>(() => HomeController(Get.find<ContactRepository>()));
  }
}
