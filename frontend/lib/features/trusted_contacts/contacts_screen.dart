import 'package:flutter/material.dart';

import '../../core/config/env.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../data/models/contact_model.dart';
import '../../data/repositories/sos_repository.dart';
import '../../routes/app_routes.dart';
import '../sos/sos_button_widget.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  final SosRepository _repository = SosRepository(
    apiService: ApiService(client: ApiClient(baseUrl: Env.baseUrl)),
  );

  List<ContactModel> _contacts = const <ContactModel>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadContacts();
  }

  Future<void> _loadContacts() async {
    final contacts = await StorageService.instance.getTrustedContacts();
    if (!mounted) {
      return;
    }
    setState(() {
      _contacts = contacts;
      _loading = false;
    });
  }

  Future<void> _deleteContact(ContactModel contact) async {
    try {
      await _repository.deleteEmergencyContact(contact);
      final updated = _contacts
          .where((item) => item.id != contact.id)
          .toList(growable: false);
      await StorageService.instance.saveTrustedContacts(updated);
      await _loadContacts();
      if (!mounted) {
        return;
      }
      AppHelpers.showAppSnackBar(context, 'Trusted contact removed.');
    } catch (_) {
      if (!mounted) {
        return;
      }
      AppHelpers.showAppSnackBar(
        context,
        'Unable to remove the contact right now.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Trusted contacts')),
      floatingActionButton: SosButtonWidget.compact(
        onTap: () => Navigator.pushNamed(context, AppRoutes.sos),
      ),
      body: RefreshIndicator(
        onRefresh: _loadContacts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
          children: [
            Text(
              'Build the circle that receives emergency alerts and live tracking updates.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            CustomButton(
              label: 'Add contact',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: () async {
                await Navigator.pushNamed(context, AppRoutes.addContact);
                await _loadContacts();
              },
              variant: ButtonVariant.secondary,
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_contacts.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: const Text('No trusted contacts added yet.'),
              )
            else
              ..._contacts.map(
                (contact) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        child: Text(contact.name.substring(0, 1).toUpperCase()),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    contact.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                if (contact.isPrimary)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      'Primary',
                                      style: theme.textTheme.labelLarge
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${contact.relationship} - ${contact.phone}',
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _deleteContact(contact),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
