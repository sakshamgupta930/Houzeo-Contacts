import 'package:get/get.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/contact_details/bindings/contact_details_binding.dart';
import '../modules/contact_details/views/contact_details_view.dart';
import '../modules/contact_form/bindings/contact_form_binding.dart';
import '../modules/contact_form/views/contact_form_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const initial = Routes.home;

  static final routes = [
    GetPage(
      name: _Paths.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: _Paths.contactDetails,
      page: () => const ContactDetailsView(),
      binding: ContactDetailsBinding(),
      transition: Transition.rightToLeftWithFade,
    ),
    GetPage(
      name: _Paths.contactForm,
      page: () => const ContactFormView(),
      binding: ContactFormBinding(),
      transition: Transition.downToUp,
    ),
  ];
}
