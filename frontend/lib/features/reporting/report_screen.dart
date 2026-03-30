import 'package:flutter/material.dart';

import '../../core/config/env.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../../core/services/location_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_textfield.dart';
import '../../data/models/incident_model.dart';
import '../../data/repositories/incident_repository.dart';
import '../../routes/app_routes.dart';
import '../sos/sos_button_widget.dart';
import 'evidence_upload_widget.dart';
import 'report_controller.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final _formKey = GlobalKey<FormState>();
  final _descriptionController = TextEditingController();
  final ReportController _controller = ReportController(
    repository: IncidentRepository(
      apiService: ApiService(client: ApiClient(baseUrl: Env.baseUrl)),
      storageService: StorageService.instance,
    ),
    locationService: LocationService(),
  );

  String _selectedCategory = 'Harassment';
  bool _anonymous = true;
  bool _isSubmitting = false;
  final List<EvidenceAttachment> _attachments = <EvidenceAttachment>[];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);
    final incident = await _controller.submitReport(
      category: _selectedCategory,
      description: _descriptionController.text.trim(),
      anonymous: _anonymous,
      attachments: _attachments,
    );
    if (!mounted) {
      return;
    }

    setState(() => _isSubmitting = false);
    AppHelpers.showAppSnackBar(
      context,
      incident.status == 'submitted'
          ? 'Incident submitted successfully.'
          : 'Incident saved to demo queue and ready to sync.',
    );
    _descriptionController.clear();
    _attachments.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Report incident')),
      floatingActionButton: SosButtonWidget.compact(
        onTap: () => Navigator.pushNamed(context, AppRoutes.sos),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Capture what happened with enough detail for a fast response.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                items: const [
                  DropdownMenuItem(
                    value: 'Harassment',
                    child: Text('Harassment'),
                  ),
                  DropdownMenuItem(
                    value: 'Unsafe route',
                    child: Text('Unsafe route'),
                  ),
                  DropdownMenuItem(value: 'Stalking', child: Text('Stalking')),
                  DropdownMenuItem(
                    value: 'Medical emergency',
                    child: Text('Medical emergency'),
                  ),
                ],
                decoration: const InputDecoration(labelText: 'Incident type'),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 14),
              CustomTextField(
                controller: _descriptionController,
                label: 'Description',
                hint:
                    'Describe what happened, who was involved, and what support is needed.',
                maxLines: 5,
                validator: (value) => value == null || value.trim().length < 10
                    ? 'Please add a few more details.'
                    : null,
              ),
              const SizedBox(height: 16),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Submit anonymously'),
                subtitle: const Text(
                  'Hide your profile details from the incident payload.',
                ),
                value: _anonymous,
                onChanged: (value) => setState(() => _anonymous = value),
              ),
              const SizedBox(height: 12),
              EvidenceUploadWidget(
                attachments: _attachments,
                onAdd: (attachment) {
                  setState(() => _attachments.add(attachment));
                },
                onRemove: (attachment) {
                  setState(
                    () => _attachments.removeWhere(
                      (item) => item.id == attachment.id,
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              CustomButton(
                label: 'Submit report',
                icon: Icons.send_rounded,
                onPressed: _submit,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
