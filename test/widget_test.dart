import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:houzeo_contacts/app/data/models/contact_model.dart';
import 'package:houzeo_contacts/app/data/repositories/contact_repository.dart';
import 'package:houzeo_contacts/main.dart';

class MockContactRepository implements ContactRepository {
  @override
  Stream<List<ContactModel>> watchContacts() {
    return Stream.value([
      ContactModel(
        id: '1',
        name: 'Alice',
        phone: '1234567890',
        email: 'alice@example.com',
        address: '123 Main St',
        createdAt: DateTime.now(),
      ),
    ]);
  }

  @override
  Future<List<ContactModel>> getContacts() async {
    return [
      ContactModel(
        id: '1',
        name: 'Alice',
        phone: '1234567890',
        email: 'alice@example.com',
        address: '123 Main St',
        createdAt: DateTime.now(),
      ),
    ];
  }

  @override
  Future<void> saveContact(ContactModel contact) async {}

  @override
  Future<void> deleteContact(String id) async {}

  @override
  Future<void> toggleFavorite(String id, bool isFavorite) async {}
}

void main() {
  setUp(() {
    Get.put<ContactRepository>(MockContactRepository());
  });

  tearDown(() {
    Get.reset();
  });

  testWidgets('App landing and search field smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify that the search input placeholder is present
    expect(find.text('Search contacts'), findsOneWidget);
    
    // Verify that Alice is shown
    expect(find.text('Alice'), findsOneWidget);
  });
}
