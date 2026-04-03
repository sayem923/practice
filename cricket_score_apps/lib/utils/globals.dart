import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

List<Tournament> globalTournaments = [];

// Save
Future<void> saveTournaments() async {
  final prefs = await SharedPreferences.getInstance();
  try {
    String encodedData = jsonEncode(globalTournaments.map((t) => t.toJson()).toList());
    await prefs.setString('tournaments_data', encodedData);
    print("Data Saved Successfully!");
  } catch (e) {
    print("Error saving data: $e");
  }
}

// Load
Future<void> loadTournaments() async {
  final prefs = await SharedPreferences.getInstance();
  String? encodedData = prefs.getString('tournaments_data');
  if (encodedData != null) {
    try {
      List<dynamic> decodedList = jsonDecode(encodedData);
      globalTournaments = decodedList.map((item) => Tournament.fromJson(item)).toList();
      print("Data Loaded Successfully!");
    } catch (e) {
      print("Error loading data: $e");
    }
  }
}