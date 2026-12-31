import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MaterialApp(
    debugShowCheckedModeBanner: false, home: Home()));

class Home extends StatefulWidget {
  const Home({super.key});
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  late final WebViewController web;

  @override
  void initState() {
    super.initState();
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('Csv', onMessageReceived: (m) {
        Clipboard.setData(ClipboardData(text: m.message));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('CSV copied. Paste it into Sheets or a message.')));
      })
      ..setOnJavaScriptConfirmDialog((request) async {
        final ok = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            content: Text(request.message),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel')),
              TextButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('OK')),
            ],
          ),
        );
        return ok ?? false;
      })
      ..setNavigationDelegate(NavigationDelegate(
        onPageFinished: (_) => web.runJavaScript('''
          document.getElementById('printBtn').style.display = 'none';
          URL.createObjectURL = function (b) {
            b.text().then(function (t) { Csv.postMessage(t); });
            return '#';
          };
          HTMLAnchorElement.prototype.click = function () {};
        '''),
      ))
      ..loadFlutterAsset('assets/calculator.html');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFF14532D),
        body: SafeArea(child: WebViewWidget(controller: web)),
      );
}
