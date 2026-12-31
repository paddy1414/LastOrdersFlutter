import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../widgets/async_view.dart';

/// [url] as a web address, or null if it isn't one we should open.
Uri? webAddress(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null && uri.isScheme('https') && uri.host.isNotEmpty
      ? uri
      : null;
}

class WebScreen extends StatefulWidget {
  const WebScreen({super.key, required this.title, required this.url});

  final String title;
  final Uri url;

  @override
  State<WebScreen> createState() => _WebScreenState();
}

class _WebScreenState extends State<WebScreen> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) => webAddress(request.url) == null
              ? NavigationDecision.prevent
              : NavigationDecision.navigate,
          onPageFinished: (_) => _update(loading: false, failed: _failed),
          onWebResourceError: (error) {
            if (error.isForMainFrame ?? false) {
              _update(loading: false, failed: true);
            }
          },
        ),
      )
      ..loadRequest(widget.url);
  }

  void _update({required bool loading, required bool failed}) {
    if (!mounted) return;
    setState(() {
      _loading = loading;
      _failed = failed;
    });
  }

  void _retry() {
    _update(loading: true, failed: false);
    _controller.loadRequest(widget.url);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.title)),
    body: _failed
        ? Message(
            "This page couldn't be loaded.",
            action: FilledButton(
              onPressed: _retry,
              child: const Text('Try again'),
            ),
          )
        : Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_loading) const LinearProgressIndicator(),
            ],
          ),
  );
}
