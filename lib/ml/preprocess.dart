import 'dart:typed_data';
import 'package:image/image.dart' as img;

const _inputSize = 224;

Object preprocess(Uint8List bytes){
  // 1. decode + fix camera rotation
  final decoded = img.decodeImage(bytes);
  if (decoded == null) throw const FormatException( 'could not decode image');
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
  return input;
}