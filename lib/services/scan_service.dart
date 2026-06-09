import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import '../core/scan_models.dart';
import 'scan_image_validator.dart';

class _ModelMeta {
  _ModelMeta({
    required this.labels,
    required this.inputWidth,
    required this.inputHeight,
    required this.preprocess,
  });

  final List<String> labels;
  final int inputWidth;
  final int inputHeight;
  final String preprocess;
}

class ScanService extends ChangeNotifier {
  ScanService();

  Interpreter? _diseaseInterpreter;
  Interpreter? _ripenessInterpreter;
  _ModelMeta? _diseaseMeta;
  _ModelMeta? _ripenessMeta;
  Map<String, dynamic>? _routing;

  bool _diseaseReady = false;
  bool _ripenessReady = false;
  bool _loading = false;
  String? _error;

  bool get isReady => _diseaseReady && _ripenessReady;
  bool get isLoading => _loading;
  String? get error => _error;

  static const _diseaseAsset = 'assets/models/disease_mobilenetv2.tflite';
  static const _ripenessAsset = 'assets/models/ripeness_efficientnet.tflite';
  static const _diseaseMetaAsset = 'assets/models/disease_mobilenetv2_meta.json';
  static const _ripenessMetaAsset = 'assets/models/ripeness_efficientnet_meta.json';

  Future<void> ensureLoaded() async {
    await ensureForMode('leaf');
    await ensureForMode('ripeness');
  }

  Future<void> ensureForMode(String mode) async {
    if (mode == 'ripeness') {
      if (_ripenessReady) return;
    } else {
      if (_diseaseReady) return;
    }

    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _routing ??= jsonDecode(
        await rootBundle.loadString('assets/models/scan_routing.json'),
      ) as Map<String, dynamic>;

      if (mode == 'ripeness') {
        _ripenessMeta ??= await _loadMeta(_ripenessMetaAsset);
        _ripenessInterpreter ??= await _loadInterpreter(_ripenessAsset);
        _ripenessReady = true;
      } else {
        _diseaseMeta ??= await _loadMeta(_diseaseMetaAsset);
        _diseaseInterpreter ??= await _loadInterpreter(_diseaseAsset);
        _diseaseReady = true;
      }
    } catch (e, st) {
      _error = 'Failed to load scan model: $e';
      debugPrint(_error);
      debugPrintStack(stackTrace: st);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  /// Copy asset to app storage then load — more reliable than direct asset load on some devices.
  Future<Interpreter> _loadInterpreter(String assetPath) async {
    final bytes = await rootBundle.load(assetPath);
    final buffer = bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes);

    final options = InterpreterOptions()..threads = 2;
    if (Platform.isAndroid) {
      options.useNnApiForAndroid = false;
    }

    try {
      return Interpreter.fromBuffer(buffer, options: options);
    } catch (_) {
      final dir = await getApplicationDocumentsDirectory();
      final fileName = assetPath.split('/').last;
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(buffer, flush: true);
      return Interpreter.fromFile(file, options: options);
    }
  }

  Future<_ModelMeta> _loadMeta(String path) async {
    final raw = await rootBundle.loadString(path);
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return _ModelMeta(
      labels: (map['labels'] as List).cast<String>(),
      inputWidth: map['input_width'] as int? ?? 224,
      inputHeight: map['input_height'] as int? ?? 224,
      preprocess: map['preprocess'] as String? ?? 'scale_0_1',
    );
  }

  Future<ScanInferenceResult> analyze({
    required String mode,
    required Uint8List imageBytes,
  }) async {
    await ensureForMode(mode);
    final ready = mode == 'ripeness' ? _ripenessReady : _diseaseReady;
    if (!ready) {
      throw StateError(_error ?? 'Scan model not loaded');
    }

    if (mode == 'ripeness') {
      return _run(
        interpreter: _ripenessInterpreter!,
        meta: _ripenessMeta!,
        mode: mode,
        imageBytes: imageBytes,
      );
    }

    return _run(
      interpreter: _diseaseInterpreter!,
      meta: _diseaseMeta!,
      mode: mode,
      imageBytes: imageBytes,
      allowedIndices: _allowedIndices(mode),
    );
  }

  Future<ScanInferenceResult> analyzeFile({
    required String mode,
    required String imagePath,
  }) async {
    final bytes = await File(imagePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw StateError('Could not decode image');
    }

    ScanImageValidator.validateBeforeAnalysis(mode: mode, image: decoded);

    final result = await analyze(mode: mode, imageBytes: bytes);
    ScanImageValidator.validateAfterAnalysis(mode: mode, result: result, image: decoded);
    return result;
  }

  List<int>? _allowedIndices(String mode) {
    final modes = _routing?['disease']?['modes'] as Map<String, dynamic>?;
    final cfg = modes?[mode] as Map<String, dynamic>?;
    if (cfg == null) return null;
    return (cfg['class_indices'] as List).cast<int>();
  }

  Future<ScanInferenceResult> _run({
    required Interpreter interpreter,
    required _ModelMeta meta,
    required String mode,
    required Uint8List imageBytes,
    List<int>? allowedIndices,
  }) async {
    final decoded = img.decodeImage(imageBytes);
    if (decoded == null) {
      throw StateError('Could not decode image');
    }

    final resized = img.copyResize(
      decoded,
      width: meta.inputWidth,
      height: meta.inputHeight,
      interpolation: img.Interpolation.average,
    );

    final flatInput = _buildInputBuffer(resized, meta);
    final inputShape = interpreter.getInputTensor(0).shape;
    final input = _reshape(flatInput, inputShape);

    final outputShape = interpreter.getOutputTensor(0).shape;
    final outSize = outputShape.reduce((a, b) => a * b);
    final output = _reshape(List<double>.filled(outSize, 0), outputShape);

    interpreter.run(input, output);

    final flatOutput = _flatten(output);
    final probs = List<double>.generate(meta.labels.length, (i) {
      if (i >= flatOutput.length) return 0.0;
      return flatOutput[i];
    });

    final scores = <String, double>{};
    for (var i = 0; i < meta.labels.length; i++) {
      scores[meta.labels[i]] = probs[i];
    }

    var bestIdx = 0;
    var bestProb = -1.0;
    final indices = allowedIndices ?? List.generate(meta.labels.length, (i) => i);
    for (final i in indices) {
      if (i < probs.length && probs[i] > bestProb) {
        bestProb = probs[i];
        bestIdx = i;
      }
    }

    final labelKey = meta.labels[bestIdx];
    return ScanInferenceResult(
      mode: mode,
      labelKey: labelKey,
      displayName: _displayLabel(labelKey),
      confidence: bestProb * 100,
      allScores: scores,
    );
  }

  Float32List _buildInputBuffer(img.Image image, _ModelMeta meta) {
    final h = meta.inputHeight;
    final w = meta.inputWidth;
    final scale = meta.preprocess == 'scale_0_1';
    final buffer = Float32List(h * w * 3);
    var i = 0;
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = image.getPixel(x, y);
        if (scale) {
          buffer[i++] = p.r / 255.0;
          buffer[i++] = p.g / 255.0;
          buffer[i++] = p.b / 255.0;
        } else {
          buffer[i++] = p.r.toDouble();
          buffer[i++] = p.g.toDouble();
          buffer[i++] = p.b.toDouble();
        }
      }
    }
    return buffer;
  }

  String _displayLabel(String key) {
    return key
        .split('_')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  List<double> _flatten(dynamic tensor) {
    if (tensor is List) {
      return tensor.expand(_flatten).toList();
    }
    return [(tensor as num).toDouble()];
  }

  dynamic _reshape(List<num> data, List<int> shape) {
    if (shape.isEmpty) return data;
    if (shape.length == 1) return data;
    final stride = shape.sublist(1).reduce((a, b) => a * b);
    return List.generate(shape[0], (i) => _reshape(data.sublist(i * stride, (i + 1) * stride), shape.sublist(1)));
  }

  @override
  void dispose() {
    _diseaseInterpreter?.close();
    _ripenessInterpreter?.close();
    super.dispose();
  }
}
