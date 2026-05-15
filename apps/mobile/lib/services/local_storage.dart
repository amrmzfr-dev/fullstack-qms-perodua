import "package:shared_preferences/shared_preferences.dart";
import "package:uuid/uuid.dart";

class LocalStorage {
  static const String _keyBooking = "booking_id";
  static const String _keyBookingSummary = "booking_summary";
  static const String _keyTicket = "ticket_id";
  static const String _keyDevice = "device_token";

  static Future<String> getOrCreateDeviceToken() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_keyDevice);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    const uuid = Uuid();
    final token = uuid.v4();
    await prefs.setString(_keyDevice, token);
    return token;
  }

  static Future<void> saveBookingId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBooking, id);
  }

  static Future<String?> getBookingId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBooking);
  }

  static Future<void> saveBookingDetails(String id, String displaySummary) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBooking, id);
    await prefs.setString(_keyBookingSummary, displaySummary);
  }

  static Future<String?> getBookingSummary() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBookingSummary);
  }

  static Future<void> saveTicketId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyTicket, id);
  }

  static Future<String?> getTicketId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyTicket);
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyBooking);
    await prefs.remove(_keyBookingSummary);
    await prefs.remove(_keyTicket);
    await prefs.remove(_keyDevice);
  }
}
