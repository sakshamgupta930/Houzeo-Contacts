import 'package:get/get.dart';
import '../controllers/contact_details_controller.dart';
import '../../../data/repositories/contact_repository.dart';

class ContactDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ContactDetailsController>(
      () => ContactDetailsController(
        Get.find<ContactRepository>(),
      ),
    );
  }
}
