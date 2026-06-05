import 'package:get/get.dart';
import '../data/repositories/contact_repository.dart';
import '../data/repositories/hybrid_repository.dart';
import '../data/repositories/sqlite_repository.dart';
import '../data/repositories/firestore_repository.dart';

class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(SqliteContactRepository(), permanent: true);
    Get.put(FirestoreContactRepository(), permanent: true);
    Get.put<ContactRepository>(HybridContactRepository(), permanent: true);
  }
}
