import '../models/contact_model.dart';

abstract class ContactRepository {
  Stream<List<ContactModel>> watchContacts();
  Future<List<ContactModel>> getContacts();
  Future<void> saveContact(ContactModel contact);
  Future<void> deleteContact(String id);
  Future<void> toggleFavorite(String id, bool isFavorite);
}
