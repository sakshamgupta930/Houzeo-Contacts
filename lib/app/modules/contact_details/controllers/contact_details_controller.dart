import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';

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
      final updated = contacts.firstWhereOrNull((c) => c.id == contact.value.id);
      if (updated != null) {
        contact.value = updated;
      }
    });
  }

  Future<void> toggleFavorite() async {
    try {
      final updatedVal = !contact.value.isFavorite;
      await _repository.toggleFavorite(contact.value.id, updatedVal);
    } catch (e) {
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
          content: const Text('This contact will be permanently deleted from your device.'),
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
      await _repository.deleteContact(contact.value.id);
      Get.back(); // close dialog
      Get.back(); // Go back to Home list view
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
