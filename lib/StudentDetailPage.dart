import 'package:flutter/material.dart';

class StudentDetailPage extends StatelessWidget {
  final Map<String, dynamic> student;

  StudentDetailPage({required this.student});

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic> answers = Map<String, dynamic>.from(student["answers"]);

    return Scaffold(
      appBar: AppBar(title: Text(student["name"])),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            "Survey Answers:",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 16),

          // 🔹 Loop through all answers
          ...answers.entries.map((entry) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(
                  entry.key,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  entry.value?.toString() ?? "No answer",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
