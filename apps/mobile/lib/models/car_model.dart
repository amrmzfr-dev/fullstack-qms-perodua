class CarModel {
  const CarModel({required this.id, required this.name});

  final String id;
  final String name;

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json["id"] as String,
      name: json["name"] as String,
    );
  }
}
