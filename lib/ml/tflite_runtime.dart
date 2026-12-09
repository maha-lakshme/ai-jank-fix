import 'dart:isolate';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'preprocess.dart';

Interpreter createInterpreter(Uint8List modelBytes)=>Interpreter.fromBuffer(modelBytes,options: InterpreterOptions()..threads=4);

String classifyBytes(Interpreter interpreter,List<String> labels,Uint8List bytes) {
  final sw = Stopwatch()
    ..start();
  final input = preprocess(bytes);
  final prepMs = sw.elapsedMilliseconds;
  // 4. run the model
  final output = [List<double>.filled(1001, 0)];
  interpreter.run(input, output);
  debugPrint('preprocess $prepMs ms, inference ${sw.elapsedMilliseconds - prepMs}ms on ${Isolate.current.debugName}');
  // 5. pick the best class
  final scores = output[0];
  var best = 0;
  for (var i = 1; i < scores.length; i++) {
    if (scores[i] > scores[best]) best = i;
  }

  debugPrint('classify took ${sw.elapsedMilliseconds} ms');
  final label = best < labels.length ? labels[best] : 'class $best';
  return '$label (${(scores[best] * 100).toStringAsFixed(1)}%)';
}