import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TokenWebViewPage extends StatefulWidget {
  final String ssoToken; // This is the Session Transfer Token (STT)
  const TokenWebViewPage({super.key, required this.ssoToken});

  @override
  State<TokenWebViewPage> createState() => _TokenWebViewPageState();
}

class _TokenWebViewPageState extends State<TokenWebViewPage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  // ✅ Auth0 domain — must match exactly what is in Auth0 Dashboard
  static const String auth0Domain = 'dev-84zf0qo2651tqw4e.us.auth0.com';

  // ✅ Your GitHub Pages web app URL
  static const String webAppUrl =
      'https://priyesh-tiwari.github.io/auth0-sso-web/';

  @override
  void initState() {
    super.initState();

    // Create WebView controller with JavaScript enabled
    // JavaScript MUST be enabled — cookie injection uses JavaScript
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) => setState(() => _isLoading = true),
          onPageFinished: (_) => setState(() => _isLoading = false),
          onWebResourceError: (error) {
            debugPrint('❌ WebView error: ${error.description}');
          },
        ),
      );

    // Start the STT cookie injection flow
    _loadWithSSOCookie();
  }

  Future<void> _loadWithSSOCookie() async {
    setState(() => _isLoading = true);

    // ─────────────────────────────────────────────────────────
    // STEP 1: Open Auth0's domain first inside WebView
    //
    // WHY?
    // A cookie can only be set on a domain if the WebView is
    // currently visiting that domain.
    // We need to set cookie on auth0.com domain.
    // So we must visit auth0.com first.
    //
    // Auth0 server is at this exact domain:
    // dev-84zf0qo2651tqw4e.us.auth0.com
    // ─────────────────────────────────────────────────────────
    await _controller.loadRequest(
      Uri.parse('https://$auth0Domain'),
    );

    // ─────────────────────────────────────────────────────────
    // STEP 2: Inject STT as a cookie on Auth0's domain
    //
    // WHY COOKIE and not URL param?
    // Auth0's /authorize endpoint ONLY reads the STT from a
    // cookie on its own domain. It completely ignores URL params.
    //
    // Cookie name MUST be: auth0_session_transfer_token
    // (Auth0 specifically looks for this exact name)
    //
    // domain= must match auth0Domain exactly
    // secure = only send over HTTPS (never HTTP)
    // SameSite=None = allow cross-site requests
    //   (needed because website redirects to auth0.com)
    // ─────────────────────────────────────────────────────────
    await _controller.runJavaScript(
      "document.cookie = 'auth0_session_transfer_token=${widget.ssoToken}; "
      "path=/; "
      "domain=$auth0Domain; "
      "secure; "
      "SameSite=None';",
    );

    debugPrint('✅ STT cookie injected on Auth0 domain');

    // ─────────────────────────────────────────────────────────
    // STEP 3: Now open your actual website
    //
    // What happens next (automatically):
    // 1. Website loads
    // 2. Website JS calls auth0.com/authorize
    // 3. WebView navigates to auth0.com/authorize
    // 4. WebView automatically sends the cookie we set in Step 2
    //    (because WebView sends all cookies for a domain
    //     automatically when visiting that domain)
    // 5. Auth0 finds the STT cookie ✅
    // 6. Auth0 verifies STT ✅
    // 7. Auth0 skips login screen ✅
    // 8. Auth0 redirects back to website with ?code=ABC
    // 9. Website exchanges code for tokens
    // 10. Website shows "Welcome John!" ✅
    // ─────────────────────────────────────────────────────────
    await _controller.loadRequest(Uri.parse(webAppUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text(
          'SSO Web View',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          // Reload button — useful for debugging
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadWithSSOCookie,
            tooltip: 'Reload with SSO',
          ),
        ],
      ),
      body: Stack(
        children: [
          // The WebView
          WebViewWidget(controller: _controller),

          // Loading spinner shown while page is loading
          if (_isLoading)
            const Center(
              child: CircularProgressIndicator(color: Colors.indigo),
            ),
        ],
      ),
    );
  }
}