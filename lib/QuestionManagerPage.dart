import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class QuestionManagerPage extends StatefulWidget {
  @override
  _QuestionManagerPageState createState() => _QuestionManagerPageState();
}

class _QuestionManagerPageState extends State<QuestionManagerPage> {
  final Box box = Hive.box('myBox');
  final TextEditingController questionController = TextEditingController();
  final TextEditingController choiceController = TextEditingController();

  List<Map<String, dynamic>> questions = [];
  List<String> currentChoices = [];

  @override
  void initState() {
    super.initState();
    questions = List<Map<String, dynamic>>.from(box.get("questions", defaultValue: []));
  }

  void saveQuestion() {
    if (questionController.text.isEmpty) return;

    questions.add({
      "question": questionController.text,
      "choices": List<String>.from(currentChoices),
    });

    box.put("questions", questions);

    questionController.clear();
    choiceController.clear();
    currentChoices.clear();
    setState(() {});
  }

  void addChoice() {
    if (choiceController.text.isNotEmpty) {
      currentChoices.add(choiceController.text);
      choiceController.clear();
      setState(() {});
    }
  }

  void deleteQuestion(int index) {
    questions.removeAt(index);
    box.put("questions", questions);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("🧩 Manage Questions"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Input for question
            TextField(
              controller: questionController,
              decoration: InputDecoration(
                labelText: "Enter Question",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 8),

            // Add choices
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: choiceController,
                    decoration: InputDecoration(
                      hintText: "Add a choice (optional)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                SizedBox(width: 8),
                ElevatedButton(
                  onPressed: addChoice,
                  child: Text("Add"),
                ),
              ],
            ),
            if (currentChoices.isNotEmpty)
              Wrap(
                spacing: 6,
                children: currentChoices
                    .map((c) => Chip(label: Text(c)))
                    .toList(),
              ),

            SizedBox(height: 8),
            ElevatedButton(
              onPressed: saveQuestion,
              child: Text("Save Question"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                minimumSize: Size(double.infinity, 40),
              ),
            ),

            Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: questions.length,
                itemBuilder: (context, index) {
                  final q = questions[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 6),
                    child: ListTile(
                      title: Text(q["question"]),
                      subtitle: q["choices"].isEmpty
                          ? Text("Text answer")
                          : Text("Choices: ${q["choices"].join(", ")}"),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteQuestion(index),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
