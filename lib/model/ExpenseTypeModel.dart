class ExpenseTypeModel {
  final int id;
  final String name;

  ExpenseTypeModel({required this.id, required this.name});

  factory ExpenseTypeModel.fromJson(Map<String, dynamic> json) {
    return ExpenseTypeModel(
      id: json['id'],
      name: json['expenseTypeName'],
    );
  }
}
