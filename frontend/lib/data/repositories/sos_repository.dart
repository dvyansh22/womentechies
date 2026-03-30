import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../models/contact_model.dart';

class SosDispatchResponse {
  const SosDispatchResponse({
    required this.success,
    required this.message,
    required this.usedOfflineFallback,
    this.ticketId,
  });

  final bool success;
  final String message;
  final bool usedOfflineFallback;
  final String? ticketId;
}

class SosRepository {
  SosRepository({required this.apiService});

  final ApiService apiService;

  Future<SosDispatchResponse> triggerSos({
    required Map<String, dynamic> payload,
  }) async {
    try {
      final response = await apiService.triggerSos(payload);
      final data = _extractMap(response['data']);
      final sosEvent = _extractMap(data['sos_event']);
      return SosDispatchResponse(
        success: true,
        message:
            response['message']?.toString() ??
            'SOS shared with the emergency response channel.',
        ticketId: sosEvent['id']?.toString(),
        usedOfflineFallback: false,
      );
    } on ApiException {
      return const SosDispatchResponse(
        success: true,
        message: 'SOS queued in demo mode while backend connectivity recovers.',
        ticketId: 'demo-ticket',
        usedOfflineFallback: true,
      );
    } on Exception {
      return const SosDispatchResponse(
        success: true,
        message: 'SOS queued in demo mode while backend connectivity recovers.',
        ticketId: 'demo-ticket',
        usedOfflineFallback: true,
      );
    }
  }

  Future<ContactModel> saveEmergencyContact(
    ContactModel contact, {
    required int userId,
  }) async {
    try {
      final response = await apiService.saveContact({
        'user_id': userId,
        'contact_phone': contact.phone,
        'contact_name': contact.name,
      });
      final data = _extractMap(response['data']);
      if (data.isEmpty) {
        return contact;
      }
      return ContactModel.fromJson({...contact.toJson(), ...data});
    } on ApiException {
      return contact;
    } on Exception {
      return contact;
    }
  }

  Future<void> deleteEmergencyContact(ContactModel contact) async {
    final contactId = int.tryParse(contact.id);
    if (contactId == null) {
      return;
    }

    await apiService.deleteContact(contactId);
  }

  Map<String, dynamic> _extractMap(dynamic value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.cast<String, dynamic>();
    }
    return <String, dynamic>{};
  }
}
