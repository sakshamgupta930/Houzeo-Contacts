import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';
import '../../home/controllers/home_controller.dart';

class ContactDetailsController extends GetxController {
  final ContactRepository _repository;

  ContactDetailsController(this._repository);

  late final Rx<ContactModel> contact;
  StreamSubscription? _contactsSubscription;
  final isDeleting = false.obs;

  @override
  void onInit() {
    super.onInit();
    final ContactModel initialContact = Get.arguments as ContactModel;
    contact = initialContact.obs;

    // Listen to updates from repository stream to stay in sync
    _contactsSubscription = _repository.watchContacts().listen((contacts) {
      final updated = contacts.firstWhereOrNull(
        (c) => c.id == contact.value.id,
      );
      if (updated != null) {
        contact.value = updated;
      }
    });
  }

  Future<void> toggleFavorite() async {
    final original = contact.value;
    final updatedVal = !original.isFavorite;

    // Optimistic update
    contact.value = original.copyWith(isFavorite: updatedVal);

    // Synchronize state with HomeController UI
    if (Get.isRegistered<HomeController>()) {
      Get.find<HomeController>().toggleFavoriteLocal(original.id, updatedVal);
    }

    try {
      await _repository.toggleFavorite(original.id, updatedVal);
    } catch (e) {
      // Revert if error occurs
      contact.value = original;
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().toggleFavoriteLocal(original.id, original.isFavorite);
      }
      Get.snackbar('Error', 'Failed to update favorite status');
    }
  }

  Future<void> callContact() async {
    final phone = contact.value.phone;
    if (phone.isEmpty) {
      Get.snackbar('Error', 'No phone number available');
      return;
    }

    // Remove space and special characters except +
    final formattedPhone = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: formattedPhone);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar('Error', 'Could not launch dialer');
      }
    } catch (e) {
      Get.snackbar('Error', 'Error launching dialer: $e');
    }
  }

  Future<void> sendEmail() async {
    final email = contact.value.email;
    if (email.isEmpty) {
      Get.snackbar('Error', 'No email address available');
      return;
    }
    final Uri uri = Uri(scheme: 'mailto', path: email);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        Get.snackbar('Error', 'Could not launch email client');
      }
    } catch (e) {
      Get.snackbar('Error', 'Error launching email client: $e');
    }
  }

  void confirmDelete(BuildContext context) {
    Get.dialog(
      Obx(
        () => AlertDialog(
          title: const Text('Delete contact?'),
          content: const Text(
            'This contact will be permanently deleted from your device.',
          ),
          actions: [
            TextButton(
              onPressed: isDeleting.value ? null : () => Get.back(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: isDeleting.value
                  ? null
                  : () async {
                      await _delete();
                    },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: isDeleting.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                      ),
                    )
                  : const Text('Delete'),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  Future<void> _delete() async {
    try {
      isDeleting.value = true;
      final contactId = contact.value.id;
      
      // Delete from database
      await _repository.deleteContact(contactId);
      
      // Update HomeController UI state instantly
      if (Get.isRegistered<HomeController>()) {
        Get.find<HomeController>().removeContactLocal(contactId);
      }
      
      Get.back(closeOverlays: true); // Closes the alert dialog and pops the details screen back to Home
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete contact');
    } finally {
      isDeleting.value = false;
    }
  }

  @override
  void onClose() {
    _contactsSubscription?.cancel();
    super.onClose();
  }
}
