import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/contact_form_controller.dart';

class ContactFormView extends GetView<ContactFormController> {
  const ContactFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final isEdit = controller.isEditMode;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit contact' : 'Create contact'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Get.back(),
          tooltip: 'Cancel',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Obx(
              () => FilledButton(
                onPressed: controller.isLoading.value
                    ? null
                    : controller.saveContact,
                child: controller.isLoading.value
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white70,
                          ),
                        ),
                      )
                    : const Text('Save'),
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: controller.formKey,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(24.0),
          child: Center(
            child: Container(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ), // Responsive alignment
              child: Column(
                children: [
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: controller.nameController,
                    label: 'Name',
                    icon: Icons.person_outline,
                    validator: controller.validateName,
                    keyboardType: TextInputType.name,
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: controller.phoneController,
                    label: 'Phone number',
                    icon: Icons.phone_outlined,
                    validator: controller.validatePhone,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: controller.emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    validator: controller.validateEmail,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 20),
                  _buildTextField(
                    controller: controller.addressController,
                    label: 'Address',
                    icon: Icons.map_outlined,
                    keyboardType: TextInputType.streetAddress,
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 3,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization = TextCapitalization.none,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }
}
