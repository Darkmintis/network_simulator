import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:network_simulator/network_simulator.dart';

/// HTTP timeout used by the demo so Offline / Slow 2G fail fast.
const Duration demoRequestTimeout = Duration(seconds: 10);

const String _apiBaseUrl = 'https://jsonplaceholder.typicode.com';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NetworkSimulator.init();
  runApp(const ExampleApp());
}

/// Minimal demo app - HTTP requests against a live API.
///
/// The network simulator is opened separately via the app-bar icon.
class ExampleApp extends StatelessWidget {
  const ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Example',
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      builder: (context, child) {
        return NetworkSimulator.wrap(child: child ?? const SizedBox.shrink());
      },
      home: const ApiDemoPage(),
    );
  }
}

class RequestResult {
  RequestResult({
    required this.label,
    required this.durationMs,
    this.statusCode,
    this.error,
    this.bytes,
    this.bodyPreview,
  });

  final String label;
  final int durationMs;
  final int? statusCode;
  final String? error;
  final int? bytes;
  final String? bodyPreview;
}

/// Pretty-prints JSON and keeps list responses short enough to read on-device.
String formatResponsePreview(String body) {
  try {
    final decoded = jsonDecode(body);
    const encoder = JsonEncoder.withIndent('  ');
    if (decoded is List) {
      final previewCount = decoded.length < 3 ? decoded.length : 3;
      final preview = decoded.take(previewCount).toList();
      return '${decoded.length} items (showing first $previewCount)\n'
          '${encoder.convert(preview)}';
    }
    return encoder.convert(decoded);
  } catch (_) {
    if (body.length <= 2000) return body;
    return '${body.substring(0, 2000)}\n…';
  }
}

class ApiDemoPage extends StatefulWidget {
  const ApiDemoPage({super.key});

  @override
  State<ApiDemoPage> createState() => _ApiDemoPageState();
}

class _ApiDemoPageState extends State<ApiDemoPage> {
  RequestResult? _lastResult;
  bool _loading = false;
  final http.Client _client = http.Client();

  @override
  void dispose() {
    _client.close();
    super.dispose();
  }

  Future<http.Response> _send(Future<http.Response> request) {
    return request.timeout(demoRequestTimeout);
  }

  Future<void> _run(String label, Future<http.Response> Function() call) async {
    setState(() {
      _loading = true;
      _lastResult = null;
    });

    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(call());
      stopwatch.stop();
      setState(() {
        _lastResult = RequestResult(
          label: label,
          durationMs: stopwatch.elapsedMilliseconds,
          statusCode: response.statusCode,
          bytes: response.body.length,
          bodyPreview: formatResponsePreview(response.body),
        );
      });
    } on TimeoutException {
      stopwatch.stop();
      setState(() {
        _lastResult = RequestResult(
          label: label,
          durationMs: stopwatch.elapsedMilliseconds,
          error:
              'Timed out after ${demoRequestTimeout.inSeconds} seconds. '
              'This is expected in Offline (and can happen on Slow 2G).',
        );
      });
    } catch (error) {
      stopwatch.stop();
      setState(() {
        _lastResult = RequestResult(
          label: label,
          durationMs: stopwatch.elapsedMilliseconds,
          error: error.toString(),
        );
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Example'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Tap the floating wifi bubble to start the tunnel, then try a request. '
            'Each call times out after ${demoRequestTimeout.inSeconds} seconds '
            'so Offline is easy to test.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _loading
                ? null
                : () => _run(
                    'GET /posts',
                    () => _client.get(Uri.parse('$_apiBaseUrl/posts')),
                  ),
            child: const Text('GET /posts'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _loading
                ? null
                : () => _run(
                    'GET /posts/1',
                    () => _client.get(Uri.parse('$_apiBaseUrl/posts/1')),
                  ),
            child: const Text('GET /posts/1'),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _loading
                ? null
                : () => _run(
                    'POST /posts',
                    () => _client.post(
                      Uri.parse('$_apiBaseUrl/posts'),
                      headers: {'Content-Type': 'application/json'},
                      body: '{"title":"test","body":"hello","userId":1}',
                    ),
                  ),
            child: const Text('POST /posts'),
          ),
          const SizedBox(height: 24),
          if (_loading) const Center(child: CircularProgressIndicator()),
          if (_lastResult != null && !_loading) _ResultCard(result: _lastResult!),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final RequestResult result;

  @override
  Widget build(BuildContext context) {
    final hasError = result.error != null;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(result.label, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              hasError
                  ? '${result.durationMs} ms · ${result.error}'
                  : '${result.durationMs} ms · HTTP ${result.statusCode} · '
                      '${result.bytes} bytes',
              style: TextStyle(
                color: hasError ? theme.colorScheme.error : null,
              ),
            ),
            if (result.bodyPreview != null) ...[
              const SizedBox(height: 12),
              Text('Response', style: theme.textTheme.titleSmall),
              const SizedBox(height: 8),
              SelectableText(
                result.bodyPreview!,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
