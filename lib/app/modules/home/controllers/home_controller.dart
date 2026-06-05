import 'dart:async';
import 'package:get/get.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';

class HomeController extends GetxController {
  final ContactRepository _repository;

  HomeController(this._repository);

  final RxList<ContactModel> allContacts = <ContactModel>[].obs;
  final RxList<ContactModel> filteredContacts = <ContactModel>[].obs;
  final RxInt currentTabIndex = 0.obs;
  final RxString searchQuery = ''.obs;
  final RxBool isLoading = true.obs;

  StreamSubscription? _contactsSubscription;

  @override
  void onInit() {
    super.onInit();
    _listenToContacts();
  }

  void _listenToContacts() {
    isLoading.value = true;
    _contactsSubscription = _repository.watchContacts().listen(
      (contacts) {
        allContacts.assignAll(contacts);
        _applyFilter();
        isLoading.value = false;
      },
      onError: (error) {
        isLoading.value = false;
        Get.snackbar(
          'Error',
          'Failed to load contacts: $error',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
    );
  }

  void setTabIndex(int index) {
    currentTabIndex.value = index;
    _applyFilter();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    _applyFilter();
  }

  void _applyFilter() {
    List<ContactModel> list = allContacts;

    // Filter by Tab (0 = All, 1 = Favorites)
    if (currentTabIndex.value == 1) {
      list = list.where((c) => c.isFavorite).toList();
    }

    // Filter by search query
    if (searchQuery.value.isNotEmpty) {
      final q = searchQuery.value.toLowerCase();
      list = list.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.phone.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q) ||
            c.address.toLowerCase().contains(q);
      }).toList();
    }

    // Sort by name alphabetically (case-insensitive)
    list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    filteredContacts.assignAll(list);
  }

  Future<void> toggleFavorite(ContactModel contact) async {
    try {
      await _repository.toggleFavorite(contact.id, !contact.isFavorite);
    } catch (e) {
      Get.snackbar('Error', 'Failed to update favorite status');
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await _repository.deleteContact(id);
      Get.snackbar(
        'Success',
        'Contact deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete contact');
    }
  }

  @override
  void onClose() {
    _contactsSubscription?.cancel();
    super.onClose();
  }
}
