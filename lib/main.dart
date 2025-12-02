import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(BMI_cal());

class BMI_cal extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
      ),
      home: MyHomePage(title: 'BMI Calculator'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  final String title;
  MyHomePage({Key? key, required this.title}) : super(key: key);

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Local variables (from PDF)
  double _weight = 0;
  double _height = 0;
  double _bmi = 0;

  // To store textfield inputs
  final TextEditingController weightCtrl = TextEditingController();
  final TextEditingController heightCtrl = TextEditingController();

  // Set weight
  void _setWeight(String value) {
    setState(() {
      _weight = double.tryParse(value) ?? 0;
    });
  }

  // Set height
  void _setHeight(String value) {
    setState(() {
      _height = double.tryParse(value) ?? 0;
    });
  }

  // Calculate BMI
  void _calculateBMI() {
    if (_weight <= 0 || _height <= 0) {
      _showDialog("Please enter valid weight and height.");
      return;
    }

    setState(() {
      _bmi = _weight / pow((_height / 100), 2);
    });

    // Determine health status
    String status = "";
    if (_bmi < 18.5) {
      status = "Your BMI is $_bmi\nYou have *Poor Health* (Underweight)";
    } else if (_bmi > 25) {
      status = "Your BMI is $_bmi\nYou are *Healthy*!";
    } else {
      status = "Your BMI is $_bmi\nYou have a *Normal* Body Weight";
    }

    _showDialog(status);
  }

  // Popup Dialog
  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("BMI Result"),
        content: Text(message),
        actions: [
          TextButton(
            child: Text("OK"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  // UI Layout (from PDF)
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(child: Text(widget.title)),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Weight
            Container(
              child: TextField(
                controller: weightCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Weight (kg)",
                  border: OutlineInputBorder(),
                ),
                onChanged: _setWeight,
              ),
            ),
            SizedBox(height: 20),

            // Height
            Container(
              child: TextField(
                controller: heightCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "Height (cm)",
                  border: OutlineInputBorder(),
                ),
                onChanged: _setHeight,
              ),
            ),
            SizedBox(height: 20),

            // Button
            Container(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _calculateBMI,
                child: Text("Calculate"),
              ),
            ),

            SizedBox(height: 20),

            // BMI Text
            Container(
              child: Text(
                "BMI: ${_bmi.toStringAsFixed(2)}",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
      ),
    );
  }
}
