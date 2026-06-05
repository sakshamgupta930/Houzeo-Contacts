import 'package:get/get.dart';
import 'contact_repository.dart';
import 'firestore_repository.dart';
import 'sqlite_repository.dart';
import '../models/contact_model.dart';

class HybridContactRepository implements ContactRepository {
  static bool useFirebase = false;

  FirestoreContactRepository get _firestoreRepo => Get.find<FirestoreContactRepository>();
  SqliteContactRepository get _sqliteRepo => Get.find<SqliteContactRepository>();

  ContactRepository get _activeRepo {
    if (useFirebase) {
      return _firestoreRepo;
    }
    return _sqliteRepo;
  }

  @override
  Stream<List<ContactModel>> watchContacts() {
    return _activeRepo.watchContacts();
  }

  @override
  Future<List<ContactModel>> getContacts() {
    return _activeRepo.getContacts();
  }

  @override
  Future<void> saveContact(ContactModel contact) {
    return _activeRepo.saveContact(contact);
  }

  @override
  Future<void> deleteContact(String id) {
    return _activeRepo.deleteContact(id);
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) {
    return _activeRepo.toggleFavorite(id, isFavorite);
  }
}
