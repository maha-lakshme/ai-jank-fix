import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Classifies a photo with MobileNetV2 (float32, 224x224, 1001 ImageNet classes).
class Classifier {
  static const _modelPath = 'assets/models/mobilenet_v2_float.tflite';
  static const _labelsPath = 'assets/models/labels.txt';
  static const _inputSize = 224;

  Interpreter? _interpreter;
  List<String> _labels = [];

  Future<void> load() async {
    _interpreter = await Interpreter.fromAsset(
      _modelPath,
      options: InterpreterOptions()..threads = 4,
    );
    final raw = await rootBundle.loadString(_labelsPath);
    _labels = raw.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  }

  // TODO: UI freezes while this runs (spinner stops, list won't scroll).
  // Tried wrapping it in compute() but it crashed — Interpreter can't be sent to another isolate.
  /// Returns e.g. "coffee mug (87.3%)".
  Future<String> classify(Uint8List bytes) async {
    final sw = Stopwatch()..start();

    // 1. decode + fix camera rotation
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return 'could not decode image';
    final image = img.bakeOrientation(decoded);

    // 2. centre crop to a square, then resize to the model input size
    final side = image.width < image.height ? image.width : image.height;
    final cropped = img.copyCrop(
      image,
      x: (image.width - side) ~/ 2,
      y: (image.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final resized = img.copyResize(cropped, width: _inputSize, height: _inputSize);

    // 3. normalise pixels to [-1, 1] in a [1, 224, 224, 3] list
    final input = [
      List.generate(
        _inputSize,
        (y) => List.generate(_inputSize, (x) {
          final p = resized.getPixel(x, y);
          return [(p.r - 127.5) / 127.5, (p.g - 127.5) / 127.5, (p.b - 127.5) / 127.5];
        }),
      ),
    ];

    // 4. run the model
    final output = [List<double>.filled(1001, 0)];
    _interpreter!.run(input, output);

    // 5. pick the best class
    final scores = output[0];
    var best = 0;
    for (var i = 1; i < scores.length; i++) {
      if (scores[i] > scores[best]) best = i;
    }

    debugPrint('classify took ${sw.elapsedMilliseconds} ms');
    final label = best < _labels.length ? _labels[best] : 'class $best';
    return '$label (${(scores[best] * 100).toStringAsFixed(1)}%)';
  }

  void close() => _interpreter?.close();
}
