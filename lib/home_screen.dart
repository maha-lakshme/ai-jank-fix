import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'ml/worker_classifier.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _classifier = WorkerClassifier();
  List<String> _photos = [];
  final List<String> _results = [];
  bool _busy = false;
  String _status = 'Loading model…';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _classifier.load();
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final photos = manifest
        .listAssets()
        .where((p) => p.startsWith('assets/photos/'))
        .where((p) => p.endsWith('.jpg') || p.endsWith('.jpeg') || p.endsWith('.png'))
        .toList()
      ..sort();
    if (!mounted) return;
    setState(() {
      _photos = photos.take(10).toList();
      _status = 'Ready · ${_photos.length} photos';
    });
  }

  Future<void> _classifyAll() async {
    setState(() {
      _busy = true;
      _status = 'Classifying ${_photos.length} photos…';
    });
    final sw = Stopwatch()..start();
    for (final path in _photos) {
      final data = await rootBundle.load(path);
      final result = await _classifier.classify(data.buffer.asUint8List());
      if (!mounted) return;
      setState(() => _results.insert(0, '${path.split('/').last}'));
    }
    setState(() {
      _busy = false;
      _status = 'Done · ${_photos.length} photos in ${sw.elapsedMilliseconds} ms';
    });
  }

  @override
  void dispose() {
    _classifier.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Photo Classifier')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox.square(
                    dimension: 28,
                    child: _busy
                        ? const CircularProgressIndicator(strokeWidth: 3)
                        : const Icon(Icons.check_circle_outline),
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Text(_status)),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _busy || _photos.isEmpty ? null : _classifyAll,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Classify 10 photos'),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length + 60,
              itemBuilder: (context, i) {
                if (i < _results.length) {
                  return ListTile(leading: const Icon(Icons.image_search), title: Text(_results[i]));
                }
                final n = i - _results.length + 1;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.primaries[n % Colors.primaries.length].shade200,
                    child: Text('$n'),
                  ),
                  title: Text('Gallery item $n'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
