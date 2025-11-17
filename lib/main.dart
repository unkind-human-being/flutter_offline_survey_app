import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Import your pages
import 'phone_page.dart';
import 'CheckDataPage.dart';
import 'EnterDataPage.dart';
import 'QuestionManagerPage.dart'; // 👈 Add this import

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox('myBox'); // Local storage box
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'hmmmmp mag school pa? okeyba!',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  final Box box = Hive.box('myBox');

  void showFunnyPopup(BuildContext context) {
    double randomPosition() => Random().nextDouble() * 200;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        double topPos = 100;
        double leftPos = 50;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text("POGI BA SI LUTS? 🤔"),
              content: SizedBox(
                height: 200,
                child: Stack(
                  children: [
                    Center(
                      child: Text(
                        "KAYA LUTSPOGI 😎",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Positioned(
                      left: 40,
                      bottom: 20,
                      child: ElevatedButton(
                        child: Text("YES 💯"),
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => PhonePage()),
                          );
                        },
                      ),
                    ),
                    Positioned(
                      top: topPos,
                      left: leftPos,
                      child: ElevatedButton(
                        child: Text("NO ❌"),
                        onPressed: () {
                          setState(() {
                            topPos = randomPosition();
                            leftPos = randomPosition();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Offline Data App")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: ElevatedButton(
                child: Text("Click Here!"),
                onPressed: () {
                  showFunnyPopup(context);
                },
              ),
            ),
            Spacer(),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 🧩 Manage Questions
                  ElevatedButton.icon(
                    icon: Icon(Icons.manage_accounts),
                    label: Text("Manage Questions"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      minimumSize: Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => QuestionManagerPage()),
                      );
                    },
                  ),
                  SizedBox(height: 20),

                  // 📝 Enter Data
                  ElevatedButton.icon(
                    icon: Icon(Icons.edit_note),
                    label: Text("Enter Data"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EnterDataPage()),
                      );
                    },
                  ),
                  SizedBox(height: 20),

                  // 📋 Check Data
                  ElevatedButton.icon(
                    icon: Icon(Icons.list_alt),
                    label: Text("Check Data"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blueAccent,
                      minimumSize: Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CheckDataPage()),
                      );
                    },
                  ),
                ],
              ),
            ),
            Spacer(),
          ],
        ),
      ),
    );
  }
}
