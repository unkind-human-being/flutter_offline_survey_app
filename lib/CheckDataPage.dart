import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'StudentDetailPage.dart';

class CheckDataPage extends StatefulWidget {
  @override
  _CheckDataPageState createState() => _CheckDataPageState();
}

class _CheckDataPageState extends State<CheckDataPage> {
  final Box box = Hive.box('myBox');

  Future<void> exportDataCSV() async {
    // Get students
    final rawData = box.get("students", defaultValue: []);
    List<Map<String, dynamic>> students = [];

    if (rawData is List) {
      try {
        students = rawData.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (_) {
        students = [];
      }
    }

    if (students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("No students to export")),
      );
      return;
    }

    // Build CSV
    final firstAnswers = Map<String, dynamic>.from(students.first["answers"]);
    List<String> headers = ["Name", ...firstAnswers.keys];
    List<List<String>> rows = [];
    rows.add(headers);

    for (var student in students) {
      final answers = Map<String, dynamic>.from(student["answers"]);
      List<String> row = [];
      row.add(student["name"] ?? "Unknown");
      for (var key in firstAnswers.keys) {
        row.add(answers[key]?.toString() ?? "");
      }
      rows.add(row);
    }

    String csv = rows.map((r) => r.map((e) => '"$e"').join(",")).join("\n");

    // Save file inside app’s folder
    Directory dir = await getExternalStorageDirectory() ?? await getApplicationDocumentsDirectory();
    String filePath = "${dir.path}/students_data.csv";

    File file = File(filePath);
    await file.writeAsString(csv);

    // Notify + Share
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ CSV saved at: $filePath")),
    );

    await Share.shareXFiles([XFile(filePath)], text: "📊 Student Survey Data");
  }

  @override
  Widget build(BuildContext context) {
    final rawData = box.get("students", defaultValue: []);
    List<Map<String, dynamic>> students = [];

    if (rawData is List) {
      try {
        students = rawData.map((e) => Map<String, dynamic>.from(e)).toList();
      } catch (_) {
        students = [];
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Students List"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        actions: [
          IconButton(
            icon: Icon(Icons.download),
            onPressed: exportDataCSV, // small icon in AppBar
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: students.isEmpty
                ? Center(
              child: Text(
                "🙁 No students yet.\nGo to Enter Data to add one!",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey[700]),
              ),
            )
                : ListView.separated(
              itemCount: students.length,
              separatorBuilder: (_, __) => Divider(height: 0),
              itemBuilder: (context, index) {
                final student = students[index];
                final answers = student["answers"] ?? {};
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueAccent,
                      child: Text(
                        "${index + 1}",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      student["name"] ?? "Unknown Student",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Answered ${answers.length} questions",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                    trailing: Icon(Icons.arrow_forward_ios, size: 18),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StudentDetailPage(student: student),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // 🔹 Big Button at Bottom
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ElevatedButton.icon(
              onPressed: exportDataCSV,
              icon: Icon(Icons.download),
              label: Text("Download CSV"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                minimumSize: Size(double.infinity, 50),
                textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
    );
  }
}
