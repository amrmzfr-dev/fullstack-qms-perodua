class Booking {
  const Booking({
    required this.id,
    required this.branchId,
    required this.carModelId,
    required this.serviceType,
    required this.scheduledDate,
    required this.status,
    this.ticketId,
    required this.createdAt,
  });

  final String id;
  final String branchId;
  final String carModelId;
  final String serviceType;
  final DateTime scheduledDate;
  final String status;
  final String? ticketId;
  final String createdAt;

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json["id"] as String,
      branchId: json["branch_id"] as String,
      carModelId: json["car_model_id"] as String,
      serviceType: json["service_type"] as String,
      scheduledDate: DateTime.parse(json["scheduled_date"] as String),
      status: json["status"] as String,
      ticketId: json["ticket_id"] as String?,
      createdAt: json["created_at"] as String? ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      "id": id,
      "branch_id": branchId,
      "car_model_id": carModelId,
      "service_type": serviceType,
      "scheduled_date": scheduledDate.toIso8601String().split("T").first,
      "status": status,
      if (ticketId != null) "ticket_id": ticketId,
      "created_at": createdAt,
    };
  }
}
