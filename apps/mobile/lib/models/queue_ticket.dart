class QueueTicket {
  const QueueTicket({
    required this.id,
    required this.branchId,
    this.bookingId,
    this.bayId,
    required this.ticketNumber,
    required this.status,
    required this.serviceType,
    required this.registeredAt,
    this.calledAt,
    this.completedAt,
    this.position = 0,
  });

  final String id;
  final String branchId;
  final String? bookingId;
  final String? bayId;
  final String ticketNumber;
  final String status;
  final String serviceType;
  final DateTime registeredAt;
  final DateTime? calledAt;
  final DateTime? completedAt;
  final int position;

  factory QueueTicket.fromJson(Map<String, dynamic> json) {
    return QueueTicket(
      id: json["id"] as String,
      branchId: json["branch_id"] as String,
      bookingId: json["booking_id"] as String?,
      bayId: json["bay_id"] as String?,
      ticketNumber: json["ticket_number"] as String,
      status: json["status"] as String,
      serviceType: json["service_type"] as String,
      registeredAt: DateTime.parse(json["registered_at"] as String),
      calledAt: json["called_at"] == null ? null : DateTime.parse(json["called_at"] as String),
      completedAt: json["completed_at"] == null ? null : DateTime.parse(json["completed_at"] as String),
      position: (json["position"] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      "id": id,
      "branch_id": branchId,
      "ticket_number": ticketNumber,
      "status": status,
      "service_type": serviceType,
      "registered_at": registeredAt.toIso8601String(),
      if (bookingId != null) "booking_id": bookingId,
      if (bayId != null) "bay_id": bayId,
      if (calledAt != null) "called_at": calledAt!.toIso8601String(),
      if (completedAt != null) "completed_at": completedAt!.toIso8601String(),
      "position": position,
    };
  }
}
