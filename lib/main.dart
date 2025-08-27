import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() {
  runApp(const MyApp());
}

const Color _primaryColor = Color(0xFF007A6D);
const String _baseURL = 'https://doithecao247.com';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Đổi thẻ cào 247',
      home: const MyHomePage(),
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: _primaryColor),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late final WebViewController _controller;

  final _progressValueNotifier = ValueNotifier(0);

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..enableZoom(true)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onUrlChange: (change) {
            setState(() {});
          },
          onProgress: (int progress) {
            _progressValueNotifier.value = progress;
          },
          onPageStarted: (String url) {
            _progressValueNotifier.value = 0;
          },
          onPageFinished: (String url) {
            _progressValueNotifier.value = 100;
          },
          onNavigationRequest: (request) async {
            if (request.url.startsWith(_baseURL)) {
              return NavigationDecision.navigate;
            }
            await launchUrlString(
              request.url,
              mode: LaunchMode.externalApplication,
            );
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(
        Uri.parse(_baseURL),
        headers: {'cache-control': 'no-cache'},
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }
        final canNavigate = await _controller.canGoBack();
        if (canNavigate) {
          _controller.goBack();
          return;
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Đổi thẻ cào 247'),
          foregroundColor: Colors.white,
          backgroundColor: _primaryColor,
          titleTextStyle: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(color: Colors.white),
          actions: [
            FutureBuilder(
              future: _controller.canGoBack(),
              builder: (context, snapshot) {
                return Visibility(
                  visible: snapshot.data ?? false,
                  child: IconButton(
                    icon: Icon(Icons.arrow_back),
                    onPressed: _controller.goBack,
                  ),
                );
              },
            ),
            FutureBuilder(
              future: _controller.canGoForward(),
              builder: (context, snapshot) {
                return Visibility(
                  visible: snapshot.data ?? false,
                  child: IconButton(
                    icon: Icon(Icons.arrow_forward),
                    onPressed: _controller.goForward,
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(Icons.refresh),
              onPressed: _controller.reload,
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(3),
            child: ValueListenableBuilder(
              valueListenable: _progressValueNotifier,
              builder: (context, value, child) {
                return value < 100
                    ? LinearProgressIndicator(value: value / 100.0)
                    : const SizedBox.shrink();
              },
            ),
          ),
        ),
        body: SafeArea(
          top: false,
          child: WebViewWidget(controller: _controller),
        ),
      ),
    );
  }
}
