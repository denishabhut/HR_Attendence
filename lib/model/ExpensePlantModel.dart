class PlantModel {
  final int id;
  final String name;

  PlantModel({required this.id, required this.name});

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id'],
      name: json['name'],
    );
  }
}
