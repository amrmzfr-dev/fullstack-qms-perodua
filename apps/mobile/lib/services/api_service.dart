import "package:perodua_qms_mobile/models/booking.dart";
import "package:perodua_qms_mobile/models/branch.dart";
import "package:perodua_qms_mobile/models/car_model.dart";
import "package:perodua_qms_mobile/models/queue_ticket.dart";

class ApiService {
  Future<void> setToken(String token) async {}

  Future<void> loadToken() async {}

  Future<void> _delay() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  Future<List<Branch>> getBranches() async {
    await _delay();
    const String created = "";
    return <Branch>[
      const Branch(
        id: "branch-001",
        name: "Perodua Shah Alam",
        address: "Jalan Pahat 15/1, Shah Alam",
        state: "Selangor",
        isActive: true,
        dailyCapacity: 30,
        activeBaysCount: 4,
        createdAt: created,
      ),
      const Branch(
        id: "branch-002",
        name: "Perodua Petaling Jaya",
        address: "Jalan Universiti, Petaling Jaya",
        state: "Selangor",
        isActive: true,
        dailyCapacity: 25,
        activeBaysCount: 3,
        createdAt: created,
      ),
      const Branch(
        id: "branch-003",
        name: "Perodua Klang",
        address: "Jalan Meru, Klang",
        state: "Selangor",
        isActive: true,
        dailyCapacity: 20,
        activeBaysCount: 2,
        createdAt: created,
      ),
      const Branch(
        id: "branch-004",
        name: "Perodua Cheras",
        address: "Jalan Cheras, Kuala Lumpur",
        state: "Kuala Lumpur",
        isActive: true,
        dailyCapacity: 30,
        activeBaysCount: 5,
        createdAt: created,
      ),
      const Branch(
        id: "branch-005",
        name: "Perodua Johor Bahru",
        address: "Jalan Tebrau, Johor Bahru",
        state: "Johor",
        isActive: true,
        dailyCapacity: 25,
        activeBaysCount: 3,
        createdAt: created,
      ),
      const Branch(
        id: "branch-006",
        name: "Perodua Penang",
        address: "Jalan Burma, Georgetown",
        state: "Pulau Pinang",
        isActive: true,
        dailyCapacity: 20,
        activeBaysCount: 2,
        createdAt: created,
      ),
    ];
  }

  Future<List<CarModel>> getCarModels() async {
    await _delay();
    return const <CarModel>[
      CarModel(id: "car-001", name: "Axia"),
      CarModel(id: "car-002", name: "Myvi"),
      CarModel(id: "car-003", name: "Bezza"),
      CarModel(id: "car-004", name: "Ativa"),
      CarModel(id: "car-005", name: "Aruz"),
      CarModel(id: "car-006", name: "Alza"),
    ];
  }

  Future<Booking> createBooking({
    required String branchId,
    required String carModelId,
    required String serviceType,
    required DateTime scheduledDate,
    required String deviceToken,
  }) async {
    await _delay();
    final String id = "booking-${DateTime.now().millisecondsSinceEpoch}";
    final String createdAt = DateTime.now().toUtc().toIso8601String();
    return Booking(
      id: id,
      branchId: branchId,
      carModelId: carModelId,
      serviceType: serviceType,
      scheduledDate: scheduledDate,
      status: "pending",
      ticketId: null,
      createdAt: createdAt,
    );
  }

  Future<Booking?> getTodayBooking(String deviceToken) async {
    await _delay();
    return null;
  }

  Future<void> _delayNearest() async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
  }

  Future<Branch> getNearestBranch(double lat, double lng) async {
    await _delayNearest();
    return const Branch(
      id: "branch-001",
      name: "Perodua Shah Alam",
      address: "Jalan Pahat 15/1, Shah Alam",
      state: "Selangor",
      isActive: true,
      dailyCapacity: 30,
      activeBaysCount: 4,
      createdAt: "",
    );
  }

  Future<int> getQueueLength(String branchId) async {
    await _delay();
    return 6;
  }

  Future<QueueTicket> takeQueueNumber(String branchId, {String? bookingId}) async {
    await _delay();
    final String id = "ticket-${DateTime.now().millisecondsSinceEpoch}";
    final DateTime now = DateTime.now().toUtc();
    return QueueTicket(
      id: id,
      branchId: branchId,
      bookingId: bookingId,
      bayId: null,
      ticketNumber: "A-007",
      status: "waiting",
      serviceType: "counter",
      registeredAt: now,
      calledAt: null,
      completedAt: null,
      position: 6,
    );
  }

  Future<QueueTicket> checkIn(String bookingId, String deviceToken) async {
    await _delay();
    final String id = "ticket-${DateTime.now().millisecondsSinceEpoch}";
    final DateTime now = DateTime.now().toUtc();
    return QueueTicket(
      id: id,
      branchId: "branch-001",
      bookingId: bookingId,
      bayId: null,
      ticketNumber: "A-012",
      status: "waiting",
      serviceType: "counter",
      registeredAt: now,
      calledAt: null,
      completedAt: null,
      position: 6,
    );
  }

  Future<QueueTicket> registerTicket({
    required String externalUserId,
    required String branchId,
    required String serviceType,
  }) async {
    return takeQueueNumber(branchId);
  }

  Future<QueueTicket> getTicketStatus(String ticketId) async {
    await _delay();
    final DateTime now = DateTime.now().toUtc();
    return QueueTicket(
      id: ticketId,
      branchId: "branch-001",
      bookingId: null,
      bayId: null,
      ticketNumber: "A-007",
      status: "waiting",
      serviceType: "counter",
      registeredAt: now,
      calledAt: null,
      completedAt: null,
      position: 6,
    );
  }

  Future<List<QueueTicket>> getActiveTickets(String branchId) async {
    await _delay();
    return <QueueTicket>[];
  }
}
