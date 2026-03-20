# Auth0 Native to Web SSO — Session Transfer Token (STT)

## ⚠️ Important Note

This implementation requires **Auth0 Enterprise Plan**.

> Confirmed by Auth0 staff on official community forum:
> "I don't have any information regarding when or if this feature
> will be available for plans other than Enterprise."
>
> Source: https://community.auth0.com/t/native-to-web-sso-availability/188349

---

## What This Does

```
Flutter app logs in via Auth0
        │
        ▼
Flutter generates Session Transfer Token (STT)
(one time use, expires in 60 seconds)
        │
        ▼
Flutter injects STT as cookie on Auth0 domain
inside WebView
        │
        ▼
Flutter opens website in WebView
        │
        ▼
Website redirects to auth0.com/authorize
WebView automatically sends STT cookie
        │
        ▼
Auth0 finds STT cookie — verifies it
Skips login screen completely
Returns ?code= to website
        │
        ▼
Website exchanges code for tokens
Shows user logged in — NO password asked again ✅
```

---

## Files

| File | Description |
|------|-------------|
| `lib/main.dart` | App entry point |
| `lib/login_page.dart` | Login with Auth0, get STT |
| `lib/token_webview_page.dart` | Inject STT as cookie, open website |
| `index.html` | Web page — handles Auth0 callback, shows user info |

---

## How STT is Different from Access Token

| | Access Token | Session Transfer Token |
|--|--|--|
| Passed via | URL (visible) | Cookie (hidden) |
| Lifetime | 24 hours | 60 seconds |
| Reusable | Yes | No — one time only |
| Web session | No | Yes — fully logged in |
| Security | Lower | Higher |
| Plan needed | Free | Enterprise |

---

## Auth0 Dashboard Setup Required

### 1. Flutter App (Native type)
- Type: Native
- Allowed Callback URLs:
  ```
  demo://dev-84zf0qo2651tqw4e.us.auth0.com/android/com.example.auth0_sso_poc/callback
  demo://dev-84zf0qo2651tqw4e.us.auth0.com/ios/com.example.auth0_sso_poc/callback
  ```

### 2. Web App (SPA type)
- Type: Single Page Application
- Allowed Callback URLs:
  ```
  https://priyesh-tiwari.github.io/auth0-sso-web/
  ```
- Allowed Web Origins:
  ```
  https://priyesh-tiwari.github.io
  ```

### 3. Enable Native to Web SSO
- Auth0 Dashboard → Settings → Advanced
- Enable "Native to Web SSO" toggle
- (Only available on Enterprise plan)

---

## Why Two Different Client IDs?

Flutter uses: `NqbFmp80a8z9Nzk8aIZa7uRIgemWtTcz` (Native app)
Website uses: `6t5k33D4yBdq4DxZ1dr7fgDC2yEkCrAv` (SPA app)

They are different because:
- Native app and Web app are different platforms
- Different callback URLs
- Different security settings
- Auth0 needs to identify which platform is making the request

---

## pubspec.yaml Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  auth0_flutter: ^1.4.2
  webview_flutter: ^4.7.0
```
