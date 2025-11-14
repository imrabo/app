// import 'package:flutter/services.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
// import 'package:tflite_flutter_helper_plus/tflite_flutter_helper_plus.dart';

// class MobileBertService {
//   late Interpreter _interpreter;

//   Future<void> loadModel() async {
//     _interpreter = await Interpreter.fromAsset('models/mobilebert.tflite');
//     print('MobileBERT model loaded!');
//   }

//   // Example: run inference
//   List<dynamic> runInference(List<int> inputIds, List<int> attentionMask) {
//     var input = {
//       0: [inputIds],
//       1: [attentionMask],
//     };
//     var output = {
//       0: List.filled(1 * 384, 0.0).reshape([1, 384]), // logits start
//       1: List.filled(1 * 384, 0.0).reshape([1, 384]), // logits end
//     };

//     _interpreter.runForMultipleInputs(input.values.toList(), output);
//     return [output[0], output[1]];
//   }
// }
