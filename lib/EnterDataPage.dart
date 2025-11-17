import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class EnterDataPage extends StatefulWidget {
  @override
  _EnterDataPageState createState() => _EnterDataPageState();
}

class _EnterDataPageState extends State<EnterDataPage> {
  final Box box = Hive.box('myBox');
  final Map<int, dynamic> answers = {}; // store all answers

  List<Map<String, dynamic>> questions = [];

  @override
  void initState() {
    super.initState();
    // Load custom questions from Hive
    questions = List<Map<String, dynamic>>.from(box.get("questions", defaultValue: []));
  }

  void saveData() {
    // get old students
    final rawData = box.get("students", defaultValue: []);
    List<Map<String, dynamic>> allData = [];
    if (rawData is List) {
      allData = rawData.map((e) => Map<String, dynamic>.from(e)).toList();
    }

    int studentNumber = allData.length + 1;

    // build map of question-answer pairs
    Map<String, dynamic> studentAnswers = {};
    for (int i = 0; i < questions.length; i++) {
      studentAnswers[questions[i]["question"]] = answers[i] ?? "";
    }

    allData.add({
      "name": "Student $studentNumber",
      "answers": studentAnswers,
    });

    box.put("students", allData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ Answers saved successfully!")),
    );

    Navigator.pop(context);
  }

  Widget buildQuestion(int index, Map<String, dynamic> q) {
    if (q["choices"].isEmpty) {
      // Text input question
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q["question"], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 6),
          TextField(
            onChanged: (val) => answers[index] = val,
            decoration: InputDecoration(
              hintText: "Enter your answer here...",
              border: OutlineInputBorder(),
            ),
          ),
          SizedBox(height: 20),
        ],
      );
    } else {
      // Multiple choice (radio)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(q["question"], style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ...q["choices"].map<Widget>((choice) {
            return RadioListTile(
              title: Text(choice),
              value: choice,
              groupValue: answers[index],
              onChanged: (val) {
                setState(() {
                  answers[index] = val;
                });
              },
            );
          }).toList(),
          SizedBox(height: 20),
        ],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("📝 Custom Survey"),
        backgroundColor: Colors.blueAccent,
      ),
      body: questions.isEmpty
          ? Center(
        child: Text(
          "No questions found.\nGo to Manage Questions to add some!",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 18, color: Colors.grey[700]),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ...List.generate(
              questions.length,
                  (index) => buildQuestion(index, questions[index]),
            ),
            SizedBox(height: 20),
            Center(
              child: ElevatedButton.icon(
                onPressed: saveData,
                icon: Icon(Icons.save),
                label: Text("Save Answers"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  minimumSize: Size(double.infinity, 50),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
