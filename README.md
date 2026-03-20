# Auth0 Native to Web SSO POC — Flutter (Mobile)

## What is this project?
This is a Proof of Concept (POC) Flutter mobile application that demonstrates Native to Web Single Sign On (SSO) using Auth0 SDK. The user logs in once on the mobile app and the same authentication token is passed to a real hosted webpage — proving that a single login can authenticate both mobile and web.

## What is SSO?
SSO (Single Sign On) means a user logs in once and can access multiple applications without logging in again. In this POC:
- User logs in on the Flutter mobile app using Auth0
- Auth0 returns an Access Token
- The token is passed to a real hosted webpage inside the app
- The webpage displays the token confirming the user is authenticated

In real production, instead of just displaying the token, the webpage would use it to grant the user access without asking to login again.

## What is Auth0?
Auth0 is a ready-made authentication and authorization platform. Instead of building your own login system, you use Auth0 SDK which handles everything — login screen, password security, social login (Google, Facebook), token generation and management.

## What is the Access Token?
The Access Token is a JWT (JSON Web Token) — a long encoded string that contains:
- User identity information
- Expiry time
- Permissions granted
- Issuer (Auth0 domain)

This token is the proof that the user is authenticated. It is passed to the webpage to confirm the user's identity.

## Tech Stack

| Technology | Purpose |
|------------|---------|
| Flutter | Mobile app framework (Dart language) |
| Auth0 | Authentication and authorization platform |
| auth0_flutter | Auth0 SDK for Flutter — handles login and token management |
| webview_flutter | Opens and displays the real hosted webpage inside the app |

## Project Structure
```
lib/
├── main.dart                → App entry point, initializes Flutter app
├── login_page.dart          → Shows login button, handles Auth0 login, receives token
└── token_webview_page.dart  → Opens real hosted webpage with token passed via URL
```

## How Each File Works

### main.dart
- Entry point of the Flutter app
- Initializes MaterialApp with indigo theme
- Sets LoginPage as the first screen the user sees

### login_page.dart
- Creates an Auth0 instance using the domain and client ID
- Shows a Login button on screen
- When button is pressed, calls Auth0 webAuthentication login with custom scheme 'demo'
- Auth0 opens its login screen in Chrome Custom Tab inside the app
- User enters credentials or continues with Google
- User accepts permissions on Auth0 consent screen
- Auth0 redirects back to the app via callback URL with authorization code
- App exchanges the code for an Access Token
- Navigates to TokenWebViewPage passing the token

### token_webview_page.dart
- Receives the token from LoginPage
- Creates a WebViewController
- Encodes the token using Uri.encodeComponent to handle special characters
- Loads the real hosted webpage URL with token as URL parameter
- Displays the webpage inside the app using WebViewWidget

## Auth0 Setup

### Step 1 — Create Auth0 Account
- Sign up at auth0.com
- Select Developer account

### Step 2 — Create Application
- Application Name: Flutter SSO POC
- Technology: Flutter
- Application Type: Native/Mobile App

### Step 3 — Configure Callback URLs
Add these in Auth0 Dashboard → Application Settings:

Allowed Callback URLs:
```
demo://YOUR_AUTH0_DOMAIN/android/YOUR_PACKAGE_NAME/callback
```

Allowed Logout URLs:
```
demo://YOUR_AUTH0_DOMAIN/android/YOUR_PACKAGE_NAME/callback
```

### Step 4 — Get Credentials
Note down your:
- Domain: found in Application Settings
- Client ID: found in Application Settings

## Android Configuration

### build.gradle.kts
- minSdk set to 23 (required by Auth0 Flutter SDK)
- auth0Domain placeholder set to your Auth0 domain
- auth0Scheme placeholder set to 'demo' (custom URL scheme for callback)

### AndroidManifest.xml
- Internet permission added for Auth0 server connection
- Callback intent filter added so Android knows to redirect Auth0 callback back to the app

## Setup Instructions
1. Clone this repo
2. Run `flutter pub get`
3. Replace `YOUR_AUTH0_DOMAIN` and `YOUR_CLIENT_ID` in `login_page.dart`
4. Update callback URLs in Auth0 dashboard
5. Add `google-services.json` if needed
6. Run `flutter run`

## Web Repo
https://github.com/priyesh-tiwari/auth0-sso-web

## How the Full SSO Flow Works
```
User opens app
    ↓
Clicks "Login with Auth0"
    ↓
Auth0 login screen opens in Chrome Custom Tab
    ↓
User logs in with Google or email
    ↓
User accepts permissions
    ↓
Auth0 redirects back to app via demo:// callback URL
    ↓
App receives authorization code
    ↓
App exchanges code for Access Token
    ↓
App opens real hosted webpage in WebView
    ↓
Token passed to webpage via URL parameter
    ↓
Webpage displays token — SSO complete ✅
```

## Testing
- Tested on emuator/Physical device
- Login with Google via Auth0 working
- Access Token received successfully
- Real hosted webpage opened inside app
- Token displayed on webpage confirming SSO flow