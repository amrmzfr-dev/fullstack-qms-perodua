class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.state,
    required this.isActive,
    required this.dailyCapacity,
    required this.activeBaysCount,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String address;
  final String state;
  final bool isActive;
  final int dailyCapacity;
  final int activeBaysCount;
  final String createdAt;

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json["id"] as String,
      name: json["name"] as String,
      address: json["address"] as String,
      state: json["state"] as String,
      isActive: json["is_active"] as bool,
      dailyCapacity: (json["daily_capacity"] as num?)?.toInt() ?? 0,
      activeBaysCount: (json["active_bays_count"] as num?)?.toInt() ?? 0,
      createdAt: json["created_at"] as String? ?? "",
    );
  }
}
