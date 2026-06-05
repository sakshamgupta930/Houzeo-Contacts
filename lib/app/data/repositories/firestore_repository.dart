import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact_model.dart';
import 'contact_repository.dart';

class FirestoreContactRepository implements ContactRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  CollectionReference get _contactsCollection => _firestore.collection('contacts');

  @override
  Stream<List<ContactModel>> watchContacts() {
    return _contactsCollection
        .orderBy('name')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ContactModel.fromFirestore(
              doc.data() as Map<String, dynamic>,
              doc.id,
            );
          }).toList();
        });
  }

  @override
  Future<List<ContactModel>> getContacts() async {
    final querySnapshot = await _contactsCollection.orderBy('name').get();
    return querySnapshot.docs.map((doc) {
      return ContactModel.fromFirestore(
        doc.data() as Map<String, dynamic>,
        doc.id,
      );
    }).toList();
  }

  @override
  Future<void> saveContact(ContactModel contact) async {
    if (contact.id.isEmpty) {
      await _contactsCollection.add(contact.toFirestore());
    } else {
      await _contactsCollection.doc(contact.id).set(
        contact.toFirestore(),
        SetOptions(merge: true),
      );
    }
  }

  @override
  Future<void> deleteContact(String id) async {
    await _contactsCollection.doc(id).delete();
  }

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {
    await _contactsCollection.doc(id).update({'isFavorite': isFavorite});
  }
}
