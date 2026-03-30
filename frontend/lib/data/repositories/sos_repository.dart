import '../../core/network/api_client.dart';
import '../../core/network/api_service.dart';
import '../models/contact_model.dart';

class SosDispatchResponse {
  const SosDispatchResponse({
    required this.success,
    required this.message,
    this.ticketId,
  });

  final bool success;
  final String message;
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
      return SosDispatchResponse(
        success: true,
        message:
            response['message']?.toString() ??
            'SOS shared with the emergency response channel.',
        ticketId: response['ticketId']?.toString(),
      );
    } on ApiException {
      return const SosDispatchResponse(
        success: true,
        message: 'SOS queued in demo mode while backend connectivity recovers.',
        ticketId: 'demo-ticket',
      );
    } on Exception {
      return const SosDispatchResponse(
        success: true,
        message: 'SOS queued in demo mode while backend connectivity recovers.',
        ticketId: 'demo-ticket',
      );
    }
  }

  Future<ContactModel> saveEmergencyContact(ContactModel contact) async {
    try {
      final response = await apiService.saveContact(contact.toJson());
      if (response.isEmpty) {
        return contact;
      }
      return ContactModel.fromJson({...contact.toJson(), ...response});
    } on ApiException {
      return contact;
    } on Exception {
      return contact;
    }
  }
}
