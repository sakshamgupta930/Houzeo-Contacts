part of 'app_pages.dart';

abstract class Routes {
  Routes._();
  static const home = _Paths.home;
  static const contactDetails = _Paths.contactDetails;
  static const contactForm = _Paths.contactForm;
}

abstract class _Paths {
  _Paths._();
  static const home = '/';
  static const contactDetails = '/contact-details';
  static const contactForm = '/contact-form';
}
