import 'package:flutter/material.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    Interpreter interpreter = await Interpreter.fromAsset('sign_language.tflite');

    // Check input
    var input = interpreter.getInputTensors()[0];
    print("Input shape: ${input.shape}");
    print("Input type: ${input.type}");

    // Check output
    var output = interpreter.getOutputTensors()[0];
    print("Output shape: ${output.shape}");
    print("Output type: ${output.type}");

    interpreter.close();
  } catch (e) {
    print("Error: $e");
  }
}
