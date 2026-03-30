import 'package:flutter/material.dart';

import '../../core/config/env.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../data/models/contact_model.dart';
import '../../data/repositories/sos_repository.dart';

class AddContactScreen extends StatefulWidget {
  const AddContactScreen({super.key});

  @override
  State<AddContactScreen> createState() => _AddContactScreenState();
}

class _AddContactScreenState extends State<AddContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final SosRepository _repository = SosRepository(
    apiService: ApiService(client: ApiClient(baseUrl: Env.baseUrl)),
  );

  String _relationship = 'Family';
  bool _isPrimary = false;
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);
    final storage = StorageService.instance;
    final currentUser = await storage.getCurrentUser();
    final userId = int.tryParse(currentUser?.id ?? '');
    final existingContacts = await storage.getTrustedContacts();
    final contact = ContactModel(
      id: 'contact-${DateTime.now().microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      relationship: _relationship,
      isPrimary: _isPrimary,
    );

    final syncedContact = userId == null
        ? contact
        : await _repository.saveEmergencyContact(contact, userId: userId);
    final updated = existingContacts
        .map((item) => _isPrimary ? item.copyWith(isPrimary: false) : item)
        .toList();
    updated.add(syncedContact);

    await storage.saveTrustedContacts(updated);
    if (!mounted) {
      return;
    }

    setState(() => _isSaving = false);
    AppHelpers.showAppSnackBar(context, 'Trusted contact added.');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add contact')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _nameController,
                label: 'Name',
                prefixIcon: Icons.person_outline_rounded,
                validator: (value) =>
                    AppValidators.requiredField(value, label: 'Name'),
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _phoneController,
                label: 'Phone number',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: AppValidators.phone,
              ),
              const SizedBox(height: 18),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Relationship',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: ['Family', 'Friend', 'Colleague', 'Guardian']
                    .map(
                      (item) => ChoiceChip(
                        label: Text(item),
                        selected: _relationship == item,
                        onSelected: (_) => setState(() => _relationship = item),
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 14),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _isPrimary,
                title: const Text('Set as primary emergency contact'),
                onChanged: (value) => setState(() => _isPrimary = value),
              ),
              const SizedBox(height: 18),
              CustomButton(
                label: 'Save contact',
                onPressed: _save,
                isLoading: _isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
