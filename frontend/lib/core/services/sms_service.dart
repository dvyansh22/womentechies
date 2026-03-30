import '../../data/models/contact_model.dart';
import 'location_service.dart';

class SmsDispatchResult {
  const SmsDispatchResult({
    required this.sent,
    required this.recipientCount,
    required this.message,
  });

  final bool sent;
  final int recipientCount;
  final String message;
}

class SmsService {
  Future<SmsDispatchResult> triggerFallback({
    required List<ContactModel> contacts,
    required UserLocation location,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 280));

    if (contacts.isEmpty) {
      return const SmsDispatchResult(
        sent: false,
        recipientCount: 0,
        message: 'No trusted contacts available for SMS fallback.',
      );
    }

    return SmsDispatchResult(
      sent: true,
      recipientCount: contacts.length,
      message:
          'Emergency alert shared with ${contacts.length} trusted contact${contacts.length == 1 ? '' : 's'} from ${location.label}.',
    );
  }
}
