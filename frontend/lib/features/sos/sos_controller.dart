import '../../core/services/location_service.dart';
import '../../core/services/sms_service.dart';
import '../../core/services/storage_service.dart';
import '../../data/models/contact_model.dart';
import '../../data/repositories/sos_repository.dart';

class SosActionResult {
  const SosActionResult({
    required this.message,
    required this.location,
    required this.smsResult,
    required this.usedOfflineMode,
    this.ticketId,
  });

  final String message;
  final UserLocation location;
  final SmsDispatchResult smsResult;
  final bool usedOfflineMode;
  final String? ticketId;
}

class SosController {
  SosController({
    required this.repository,
    required this.locationService,
    required this.smsService,
    required this.storageService,
  });

  final SosRepository repository;
  final LocationService locationService;
  final SmsService smsService;
  final StorageService storageService;

  Future<SosActionResult> activateSOS({required bool sendSmsFallback}) async {
    final location = await locationService.getCurrentLocation();
    final contacts = await storageService.getTrustedContacts();
    final currentUser = await storageService.getCurrentUser();
    final userId = int.tryParse(currentUser?.id ?? '');

    final response = await repository.triggerSos(
      payload: {
        if (userId != null) 'user_id': userId,
        'location': location.toJson(),
      },
    );

    final smsResult = sendSmsFallback
        ? await smsService.triggerFallback(
            contacts: contacts.where((contact) => contact.isPrimary).isNotEmpty
                ? contacts.where((contact) => contact.isPrimary).toList()
                : contacts,
            location: location,
          )
        : const SmsDispatchResult(
            sent: false,
            recipientCount: 0,
            message: 'SMS fallback skipped.',
          );

    final message = sendSmsFallback
        ? '${response.message} ${smsResult.message}'
        : response.message;

    return SosActionResult(
      message: message,
      location: location,
      smsResult: smsResult,
      usedOfflineMode: response.usedOfflineFallback,
      ticketId: response.ticketId,
    );
  }

  Future<ContactModel> saveTrustedContact(ContactModel contact) {
    return _saveTrustedContact(contact);
  }

  Future<ContactModel> _saveTrustedContact(ContactModel contact) async {
    final currentUser = await storageService.getCurrentUser();
    final userId = int.tryParse(currentUser?.id ?? '');
    if (userId == null) {
      return contact;
    }
    return repository.saveEmergencyContact(contact, userId: userId);
  }
}
