import 'package:flutter/material.dart';
import 'app_input_field.dart';

enum WeightUnit { kg, lb }
enum HeightUnit { m, cm, feetInch }

class Calculator extends StatefulWidget {
  const Calculator({super.key});

  @override
  State<Calculator> createState() => _CalculatorState();
}

class _CalculatorState extends State<Calculator> with SingleTickerProviderStateMixin {
  WeightUnit weightUnit = WeightUnit.kg;
  HeightUnit heightUnit = HeightUnit.cm;

  final TextEditingController weightController = TextEditingController();
  final TextEditingController mController = TextEditingController();
  final TextEditingController cmController = TextEditingController();
  final TextEditingController feetController = TextEditingController();
  final TextEditingController inchController = TextEditingController();

  String bmiValue = "";
  String category = "";
  String message = "";
  Color categoryColor = Colors.transparent;

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ---------------- Weight Conversion ----------------
  double? convertWeightToKg() {
    final w = double.tryParse(weightController.text.trim());
    if (w == null || w <= 0) return null;

    if (weightUnit == WeightUnit.kg) return w;
    return w * 0.45359237; // LB → KG
  }

  // ---------------- Height Conversion ----------------
  double? convertHeightToMeter() {
    if (heightUnit == HeightUnit.m) {
      final m = double.tryParse(mController.text.trim());
      if (m == null || m <= 0) return null;
      return m;
    }

    if (heightUnit == HeightUnit.cm) {
      final cm = double.tryParse(cmController.text.trim());
      if (cm == null || cm <= 0) return null;
      return cm / 100;
    }

    double? f = double.tryParse(feetController.text.trim());
    double? i = double.tryParse(inchController.text.trim());
    if (f == null || f < 0 || i == null || i < 0) return null;

    // Auto convert inches >= 12
    if (i >= 12) {
      f += (i ~/ 12);
      i = i % 12;

      feetController.text = f.toString();
      inchController.text = i.toString();
    }

    double totalInch = f * 12 + i;
    return totalInch * 0.0254;
  }

  // ---------------- Category ----------------
  void checkCategory(double bmi) {
    if (bmi < 18.5) {
      category = "Underweight";
      categoryColor = Colors.blue;
      message = "You are underweight. Try to eat nutrient-rich foods and consult a doctor if needed.";
    } else if (bmi < 25) {
      category = "Normal";
      categoryColor = Colors.green;
      message = "Great! Maintain your healthy weight with balanced diet and regular exercise.";
    } else if (bmi < 30) {
      category = "Overweight";
      categoryColor = Colors.orange;
      message = "You are overweight. Consider a healthier diet and more physical activity.";
    } else {
      category = "Obese";
      categoryColor = Colors.red;
      message = "Obesity detected. It's important to seek medical and dietary advice.";
    }
  }

  // ---------------- Calculate ----------------
  void calculateBMI() {
    final kg = convertWeightToKg();
    final m = convertHeightToMeter();

    if (kg == null || m == null || m <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Invalid input")));
      return;
    }

    final bmi = kg / (m * m);

    setState(() {
      bmiValue = bmi.toStringAsFixed(1);
      checkCategory(bmi);
      _controller.forward(from: 0); // restart animation
    });
  }

  // ---------------- Gradient Button ----------------
  Widget gradientButton() {
    return Container(
      height: 55,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A6CF7), Color(0xFF9546F7)], // Blue → Purple
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
        onPressed: calculateBMI,
        child: const Text(
          "Calculate BMI",
          style: TextStyle(fontSize: 18, color: Colors.white),
        ),
      ),
    );
  }

  //-----------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        title: const Text("BMI Calculator"),
        backgroundColor: Colors.white,
        elevation: 1,
        foregroundColor: Colors.black,
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ---------------- Card: Weight ----------------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Weight", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                SegmentedButton<WeightUnit>(
                  segments: const [
                    ButtonSegment(value: WeightUnit.kg, label: Text("KG")),
                    ButtonSegment(value: WeightUnit.lb, label: Text("LB")),
                  ],
                  selected: {weightUnit},
                  onSelectionChanged: (v) => setState(() => weightUnit = v.first),
                ),

                const SizedBox(height: 12),

                AppInputField(
                  lableText: "Enter weight",
                  controller: weightController,
                  icon: Icons.monitor_weight,
                  textInputType: TextInputType.number,
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // ---------------- Card: Height ----------------
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 3))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Height", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),

                SegmentedButton<HeightUnit>(
                  segments: const [
                    ButtonSegment(value: HeightUnit.m, label: Text("Meter")),
                    ButtonSegment(value: HeightUnit.cm, label: Text("CM")),
                    ButtonSegment(value: HeightUnit.feetInch, label: Text("Feet + Inch")),
                  ],
                  selected: {heightUnit},
                  onSelectionChanged: (v) => setState(() => heightUnit = v.first),
                ),

                const SizedBox(height: 12),

                // Fields
                if (heightUnit == HeightUnit.m)
                  AppInputField(
                    lableText: "Enter height (m)",
                    controller: mController,
                    icon: Icons.height,
                    textInputType: TextInputType.number,
                  ),

                if (heightUnit == HeightUnit.cm)
                  AppInputField(
                    lableText: "Enter height (cm)",
                    controller: cmController,
                    icon: Icons.straighten,
                    textInputType: TextInputType.number,
                  ),

                if (heightUnit == HeightUnit.feetInch)
                  Row(
                    children: [
                      Expanded(
                        child: AppInputField(
                          lableText: "Feet",
                          controller: feetController,
                          icon: Icons.height,
                          textInputType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: AppInputField(
                          lableText: "Inch",
                          controller: inchController,
                          icon: Icons.square_foot,
                          textInputType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          const SizedBox(height: 25),
          gradientButton(),
          const SizedBox(height: 25),

          // ---------------- Animated Result Card ----------------
          if (bmiValue.isNotEmpty)
            ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: categoryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    colors: [
                      categoryColor.withOpacity(1),
                      categoryColor.withOpacity(1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                        color: categoryColor.withOpacity(0.5),
                        blurRadius: 5,
                        offset: const Offset(0, 5))
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "BMI: $bmiValue",
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    Chip(
                      label: Text(
                        category,
                        style: const TextStyle(color: Colors.white),
                      ),
                      backgroundColor: categoryColor,
                    ),

                    const SizedBox(height: 18),

                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
