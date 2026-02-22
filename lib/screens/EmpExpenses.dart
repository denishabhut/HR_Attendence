import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hr_attendence/model/AppConstant.dart';
import 'package:hr_attendence/screens/DashboardScreen.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/ExpensePlantModel.dart';
import '../model/ExpenseTypeModel.dart';
import '../utiliti/AppColor.dart';

class EmployeeExpenseScreen extends StatefulWidget {
  const EmployeeExpenseScreen({super.key});

  @override
  State<EmployeeExpenseScreen> createState() => _EmployeeExpenseScreenState();
}

class _EmployeeExpenseScreenState extends State<EmployeeExpenseScreen> {
  DateTime? selectedDate;

  final TextEditingController descController = TextEditingController();
  final TextEditingController amountController = TextEditingController();

  List<PlantModel> plants = [];
  List<ExpenseTypeModel> expenseTypes = [];

  PlantModel? selectedPlant;
  ExpenseTypeModel? selectedExpenseType;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadDropdownData();
  }

  //plant
  Future<List<PlantModel>> fetchPlants() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    final response = await http.get(
      Uri.parse("${AppConstant.apiUrl}Plant/list"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );
    print("body${response.body}");
print("status${response.statusCode}");
print("url${AppConstant.apiUrl}Plant/list");
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);

      return data.map((e) => PlantModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load plants");
    }
  }

  //expenses type
  Future<List<ExpenseTypeModel>> fetchExpenseTypes() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    final response = await http.get(
      Uri.parse("${AppConstant.apiUrl}ExpenseType/expenseType"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => ExpenseTypeModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load expense types");
    }
  }

  //create expenses
  Future<int> createExpense(Map<String, dynamic> payload) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('accessToken');

    final response = await http.post(
      Uri.parse("${AppConstant.apiUrl}EmpExpense/create"),
      headers: {"Content-Type": "application/json", "Authorization": "Bearer $token",},
      body: jsonEncode(payload),
    );

    print("create${response.body}");
    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body)['id'];
    } else {
      throw Exception("Expense creation failed");
    }
  }

  Future<void> loadDropdownData() async {
    try {
      plants = await fetchPlants();
      expenseTypes = await fetchExpenseTypes();
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Widget inputTile({
    required Widget child,
    IconData? icon,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: _tileBody(child, icon),
    );
  }

  Widget dropdownTile({
    required Widget child,
    IconData? icon,
  }) {
    return _tileBody(child, icon);
  }

  Widget _tileBody(Widget child, IconData? icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColor.primarylight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(child: child),
          if (icon != null)
            Icon(icon, color: AppColor.primary),
        ],
      ),
    );
  }



  //submit
  Future<void> submitExpense() async {
    if (selectedDate == null ||
        selectedPlant == null ||
        selectedExpenseType == null ||
        amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields",style: TextStyle(color: Colors.white),),backgroundColor: Colors.redAccent,),
      );
      return;
    }

    final payload = {
      "empExpenseNo": "test12",
      "employeeId": 1,
      "expenseDate": DateFormat("yyyy-MM-dd").format(selectedDate!),
      "plantId": selectedPlant!.id,
      "expenseTypeId": selectedExpenseType!.id,
      "expenseDescription": descController.text,
      "approvingAuthority": "test",
      "calendarId": 2,
      "expenseAmount": double.parse(amountController.text),
    };

    print("payload${payload}");
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Expense Created Successfully",style: TextStyle(color: Colors.white),),backgroundColor: Colors.green,),
      );
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DashboardScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to submit expense",style: TextStyle(color: Colors.white),),backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor:AppColor.primary,
        leading: const BackButton(color: Colors.white),
        title: const Text(
          "Add Expense",
          style: TextStyle(color: Colors.white),
        ),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [

              // Expense Date
              inputTile(
                onTap: pickDate,
                icon: Icons.calendar_month,
                child: Text(
                  selectedDate == null
                      ? "Expense Date"
                      : DateFormat("dd-MM-yyyy").format(selectedDate!),
                  style: const TextStyle(fontSize: 16),
                ),
              ),

              // Select Plant
              dropdownTile(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<PlantModel>(
                    hint: const Text("Select Plant id"),
                    value: selectedPlant,
                    isExpanded: true,
                    items: plants.map((plant) {
                      return DropdownMenuItem(
                        value: plant,
                        child: Text(plant.name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() => selectedPlant = v);
                    },
                    dropdownColor: AppColor.primarylight,

                  ),
                ),
              ),

              // Select Expense Type
              dropdownTile(
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ExpenseTypeModel>(
                    hint: const Text("Select Expense Typeid"),
                    value: selectedExpenseType,
                    isExpanded: true,
                    items: expenseTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type.name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() => selectedExpenseType = v);
                    },
                  ),
                ),
              ),

              // Description
              Container(
                height: 120,
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: AppColor.primarylight,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: descController,
                  maxLines: null,
                  decoration: const InputDecoration(
                    hintText: "Enter Description",
                    border: InputBorder.none,
                  ),
                ),
              ),

              // Amount
              inputTile(
                icon: Icons.currency_rupee,
                child: TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    hintText: "Enter Amount",
                    border: InputBorder.none,
                  ),
                ),
              ),

              // Attachment
              inputTile(
                icon: Icons.attach_file,
                child: const Text(
                  "Attachment File",
                  style: TextStyle(fontSize: 16),
                ),
                onTap: () {
                  // TODO: open file picker
                },
              ),

              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  onPressed: submitExpense,
                  child: const Text(
                    "SUBMIT",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}