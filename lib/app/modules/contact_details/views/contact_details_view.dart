import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/contact_details_controller.dart';
import '../../../../app/routes/app_pages.dart';
import 'package:houzeo_contacts/app/widgets/contact_avatar.dart';

class ContactDetailsView extends GetView<ContactDetailsController> {
  const ContactDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        actions: [
          Obx(() {
            final isFav = controller.contact.value.isFavorite;
            return IconButton(
              icon: Icon(
                isFav ? Icons.star : Icons.star_border,
                color: isFav ? Colors.amber : null,
              ),
              onPressed: controller.toggleFavorite,
              tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            );
          }),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Get.toNamed(
              Routes.contactForm,
              arguments: controller.contact.value,
            ),
            tooltip: 'Edit contact',
          ),
          Obx(
            () => IconButton(
              icon: controller.isDeleting.value
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              onPressed: controller.isDeleting.value
                  ? null
                  : () => controller.confirmDelete(context),
              tooltip: 'Delete contact',
            ),
          ),
        ],
      ),
      body: Obx(() {
        final contact = controller.contact.value;

        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              const SizedBox(height: 24),
              // Avatar
              Center(
                child: ContactAvatar(
                  name: contact.name,
                  radius: 60,
                  heroTag: 'avatar_${contact.id}',
                  fontSize: 48,
                ),
              ),
              const SizedBox(height: 16),
              // Name
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Text(
                  contact.name,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Quick action buttons
              _buildQuickActions(context),
              const SizedBox(height: 32),
              // Details fields
              _buildDetailsCard(context),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    final contact = controller.contact.value;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildActionButton(
          context,
          icon: Icons.phone_outlined,
          label: 'Call',
          onTap: contact.phone.isNotEmpty ? controller.callContact : null,
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          context,
          icon: Icons.message_outlined,
          label: 'Text',
          onTap: contact.phone.isNotEmpty
              ? controller.callContact
              : null, // Dialer also supports SMS trigger in dial mode, or fallback call
        ),
        const SizedBox(width: 24),
        _buildActionButton(
          context,
          icon: Icons.email_outlined,
          label: 'Email',
          onTap: contact.email.isNotEmpty ? controller.sendEmail : null,
        ),
      ],
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final isEnabled = onTap != null;
    final buttonColor = isEnabled
        ? theme.colorScheme.primaryContainer
        : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4);
    final iconColor = isEnabled
        ? theme.colorScheme.onPrimaryContainer
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: buttonColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: isEnabled
                ? theme.colorScheme.onSurface
                : theme.colorScheme.onSurface.withValues(alpha: 0.4),
          ),
        ),
      ],
    );
  }

  Widget _buildDetailsCard(BuildContext context) {
    final theme = Theme.of(context);
    final contact = controller.contact.value;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(left: 16, top: 12, bottom: 8),
                child: Text(
                  'Contact info',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              if (contact.phone.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: Text(contact.phone),
                  subtitle: const Text('Mobile'),
                  trailing: IconButton(
                    icon: const Icon(Icons.phone_callback),
                    color: theme.colorScheme.primary,
                    onPressed: controller.callContact,
                  ),
                ),
              if (contact.email.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.email_outlined),
                  title: Text(contact.email),
                  subtitle: const Text('Email'),
                  trailing: IconButton(
                    icon: const Icon(Icons.mail_outline),
                    color: theme.colorScheme.primary,
                    onPressed: controller.sendEmail,
                  ),
                ),
              if (contact.address.isNotEmpty)
                ListTile(
                  leading: const Icon(Icons.map_outlined),
                  title: Text(contact.address),
                  subtitle: const Text('Address'),
                ),
              if (contact.phone.isEmpty &&
                  contact.email.isEmpty &&
                  contact.address.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'No details added for this contact.',
                    style: TextStyle(
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
