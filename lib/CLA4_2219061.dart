import 'dart:math';
import 'package:flutter/material.dart';

void main() => runApp(const BMICal());

class BMICal extends StatelessWidget {
  const BMICal({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BMI Calculator (Form)',
      theme: ThemeData(primarySwatch: Colors.deepPurple),
      home: const BMIFormPage(title: 'BMI Calculator'),
      debugShowCheckedModeBanner: false,
    );
  }
}

enum Gender { male, female }

class BMIFormPage extends StatefulWidget {
  const BMIFormPage({super.key, required this.title});
  final String title;

  @override
  State<BMIFormPage> createState() => _BMIFormPageState();
}

class _BMIFormPageState extends State<BMIFormPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _weightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  // FocusNodes (to jump focus to invalid field)
  final _weightFocus = FocusNode();
  final _heightFocus = FocusNode();

  Gender? _gender; // radio
  double _bmi = 0;

  @override
  void dispose() {
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _weightFocus.dispose();
    _heightFocus.dispose();
    super.dispose();
  }

  // ---------- Validators ----------
  String? _validateWeight(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Weight is required';
    final value = double.tryParse(text);
    if (value == null) return 'Enter a valid number';
    if (value <= 0) return 'Weight must be > 0';
    if (value > 400) return 'Weight looks too high';
    return null;
  }

  String? _validateHeight(String? v) {
    final text = (v ?? '').trim();
    if (text.isEmpty) return 'Height is required';
    final value = double.tryParse(text);
    if (value == null) return 'Enter a valid number';
    if (value <= 0) return 'Height must be > 0';
    if (value < 50 || value > 250) return 'Height should be 50–250 cm';
    return null;
  }

  void _calculateBMI() {
    // 1) validate form
    final isValid = _formKey.currentState?.validate() ?? false;

    // 2) additional focus handling for invalid inputs
    if (!isValid) {
      //  first invalid field
      if (_validateWeight(_weightCtrl.text) != null) {
        _weightFocus.requestFocus();
      } else if (_validateHeight(_heightCtrl.text) != null) {
        _heightFocus.requestFocus();
      }
      return;
    }

    
    _formKey.currentState?.save();

    final weight = double.parse(_weightCtrl.text.trim());
    final heightCm = double.parse(_heightCtrl.text.trim());

    setState(() {
      _bmi = weight / pow(heightCm / 100, 2);
    });

    String status;
    if (_bmi < 18.5) {
      status = "Poor Health (Underweight)";
    } else if (_bmi >= 25) {
      status = "Overweight (Needs Attention)";
    } else {
      status = "Healthy / Normal";
    }

    final genderText = _gender == null
        ? "Not selected"
        : (_gender == Gender.male ? "Male" : "Female");

    _showDialog(
      "Gender: $genderText\n"
      "BMI: ${_bmi.toStringAsFixed(2)}\n"
      "Status: $status",
    );
  }

  void _reset() {
    _formKey.currentState?.reset();
    _weightCtrl.clear();
    _heightCtrl.clear();
    setState(() {
      _gender = null;
      _bmi = 0;
    });
    _weightFocus.requestFocus();
  }

  void _showDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("BMI Result"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  InputDecoration _decor(String label) {
    // Error + focus borders so invalid field is visually highlighted
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.deepPurple.shade400, width: 2),
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Center(child: Text(widget.title))),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            children: [
              // Weight
              TextFormField(
                controller: _weightCtrl,
                focusNode: _weightFocus,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decor("Weight (kg)"),
                validator: _validateWeight,
                textInputAction: TextInputAction.next,
                onFieldSubmitted: (_) => _heightFocus.requestFocus(),
              ),
              const SizedBox(height: 18),

              // Height
              TextFormField(
                controller: _heightCtrl,
                focusNode: _heightFocus,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: _decor("Height (cm)"),
                validator: _validateHeight,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _calculateBMI(),
              ),
              const SizedBox(height: 18),

              // Gender using FormField + Radio buttons
              FormField<Gender>(
                initialValue: _gender,
                validator: (v) {
                  if (_gender == null) return 'Please select gender';
                  return null;
                },
                builder: (state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Gender",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          side: BorderSide(
                            color: state.hasError ? Colors.red : Colors.grey.shade400,
                            width: state.hasError ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            RadioListTile<Gender>(
                              title: const Text("Male"),
                              value: Gender.male,
                              groupValue: _gender,
                              onChanged: (val) {
                                setState(() => _gender = val);
                                state.didChange(val);
                              },
                            ),
                            RadioListTile<Gender>(
                              title: const Text("Female"),
                              value: Gender.female,
                              groupValue: _gender,
                              onChanged: (val) {
                                setState(() => _gender = val);
                                state.didChange(val);
                              },
                            ),
                          ],
                        ),
                      ),
                      if (state.hasError)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 12),
                          child: Text(
                            state.errorText ?? '',
                            style: const TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 22),

              // Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _calculateBMI,
                      child: const Text("Calculate"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _reset,
                      child: const Text("Reset"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // BMI Text
              Center(
                child: Text(
                  "BMI: ${_bmi.toStringAsFixed(2)}",
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
