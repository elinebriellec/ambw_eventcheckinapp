class QrService {
  static String generateCode(String eventId) {
    return 'event-checkin:$eventId';
  }

  static String? parseCode(String raw) {
    if (!raw.startsWith('event-checkin:')) return null;
    return raw.replaceFirst('event-checkin:', '');
  }

  static bool isValidCode(String raw) {
    return raw.startsWith('event-checkin:') && raw.length > 'event-checkin:'.length;
  }
}