import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import '../../../data/models/contact_model.dart';
import '../../../data/repositories/contact_repository.dart';
import '../../../routes/app_pages.dart';

class ContactFormController extends GetxController {
  final ContactRepository _repository;

  ContactFormController(this._repository);

  final formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController phoneController;
  late final TextEditingController emailController;
  late final TextEditingController addressController;

  ContactModel? _editingContact;
  bool get isEditMode => _editingContact != null;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();

    // Check if we are editing an existing contact
    if (Get.arguments is ContactModel) {
      _editingContact = Get.arguments as ContactModel;
    }

    nameController = TextEditingController(text: _editingContact?.name ?? '');
    phoneController = TextEditingController(text: _editingContact?.phone ?? '');
    emailController = TextEditingController(text: _editingContact?.email ?? '');
    addressController = TextEditingController(
      text: _editingContact?.address ?? '',
    );
  }

  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Name is required';
    }
    return null;
  }

  String? validatePhone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required';
    }

    // Simple regex for phone validation (digits, +, -, spaces, parentheses, min 5 chars)
    final phoneRegex = RegExp(r'^\+?[0-9\s\-()]{5,20}$');
    if (!phoneRegex.hasMatch(value.trim())) {
      return 'Enter a valid phone number';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Email is optional
    }

    // Standard email regex
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }
    return null;
  }

  Future<void> saveContact() async {
    if (!formKey.currentState!.validate() || isLoading.value) {
      return;
    }

    final String name = nameController.text.trim();
    final String phone = phoneController.text.trim();
    final String email = emailController.text.trim();
    final String address = addressController.text.trim();

    try {
      isLoading.value = true;
      if (isEditMode) {
        final updatedContact = _editingContact!.copyWith(
          name: name,
          phone: phone,
          email: email,
          address: address,
        );
        await _repository.saveContact(updatedContact);
      } else {
        // Generate UUID locally so it works for SQLite seamlessly
        final String newId = const Uuid().v4();
        final newContact = ContactModel(
          id: newId,
          name: name,
          phone: phone,
          email: email,
          address: address,
          isFavorite: false,
          createdAt: DateTime.now(),
        );
        await _repository.saveContact(newContact);
      }

      final message = isEditMode
          ? 'Contact updated successfully.'
          : 'Contact added successfully.';

      nameController.clear();
      phoneController.clear();
      emailController.clear();
      addressController.clear();
      _editingContact = null;

      Get.snackbar('Success', message, snackPosition: SnackPosition.BOTTOM);
      Get.offAllNamed(Routes.home);
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to save contact: $e',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    addressController.dispose();
    super.onClose();
  }
}
