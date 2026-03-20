import 'package:flutter/material.dart';
import 'package:auth0_flutter/auth0_flutter.dart';
import 'token_webview_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late Auth0 auth0;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // ✅ IMPORTANT: This is the Flutter Native app Client ID
    // Go to Auth0 Dashboard → Applications → Your Flutter App (Native type)
    // Copy the Client ID from Settings tab and paste here
    auth0 = Auth0(
      'DOMAIN', // Auth0 Domain
      'CLIENT_ID',  // Flutter App Client ID (Native)
    );
  }

  Future<void> _login() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // STEP 1: Login with Auth0
      // ✅ 'offline_access' scope is MANDATORY here
      // Without it — Auth0 does NOT give a Refresh Token
      // Without Refresh Token — ssoCredentials() will FAIL
      await auth0.webAuthentication(scheme: 'demo').login(
        scopes: {'openid', 'profile', 'email', 'offline_access'},
      );

      // STEP 2: Get Session Transfer Token (STT)
      // This sends the Refresh Token to Auth0
      // Auth0 creates a one-time STT (valid 60 seconds, single use)
      // and returns it to Flutter
      final ssoCredentials = await auth0.credentialsManager.ssoCredentials();
      final ssoToken = ssoCredentials.sessionTransferToken;

      debugPrint('✅ STT obtained successfully');

      if (!mounted) return;
      setState(() => _isLoading = false);

      // STEP 3: Navigate to WebView — pass the STT
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TokenWebViewPage(ssoToken: ssoToken),
        ),
      );

    } on CredentialsManagerException catch (e) {
      // This error comes when:
      // 1. Auth0 tenant is NOT on Enterprise plan
      // 2. Native to Web SSO feature is not enabled on tenant
      debugPrint('❌ CredentialsManagerException: ${e.message}');
      setState(() {
        _isLoading = false;
        _errorMessage =
            '❌ SSO Error: ${e.message}\n\n'
            'This feature requires Auth0 Enterprise plan.\n'
            'Native to Web SSO is not enabled on this tenant.';
      });

    } catch (e) {
      debugPrint('❌ Login error: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = '❌ Error: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F5),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_rounded, size: 80, color: Colors.indigo),
              const SizedBox(height: 24),
              const Text(
                'Auth0 SSO POC',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Login → Get STT → Open Web App (No password again)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 48),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Login with Auth0',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              // Error message shown if STT fails
              if (_errorMessage != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}