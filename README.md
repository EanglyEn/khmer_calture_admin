# Khmer Culture Admin

Admin dashboard for the Khmer Culture API. A Flutter web app for managing the content that the
Khmer Culture app and website show.

## Features

- **Sign in** with your admin email and password. The API returns a session token that expires
  after 12 hours. The token is kept in memory only, so reloading the page signs you out, and
  signing out ends the session on the API too.
- **Dashboard**: total items and records, with a breakdown by category.
- **Items**: the cultural items shown in the app and website. Search, filter by category, create,
  edit and delete. The editor fills in the right details template for each category, and shows
  the API's validation errors.
- **Records**: heritage records. Search, filter, page through, create, edit and delete.

## Requirements

- Flutter 3.38 or later
- The Khmer Culture API ([khmer-culture_api](https://github.com/EanglyEn/khmer-culture_api))
  running with an admin account (`ADMIN_EMAIL` and `ADMIN_PASSWORD` create the first one)

## Run locally

Start the API first, then:

```bash
flutter pub get
flutter run -d chrome
```

The dashboard calls `http://localhost:8080` by default. To use another API address:

```bash
flutter run -d chrome --dart-define=API_BASE_URL=https://your-api.example.com
```

Sign in with your admin email and password. When running the API locally, the first account is
in `admin.local.properties` in the API folder (`app.admin.email` and `app.admin.password`). After
5 wrong passwords, that email is blocked for 15 minutes.

## Build for the web

```bash
flutter build web --release --dart-define=API_BASE_URL=https://your-api.example.com
```

The site is in `build/web`. Serve it over HTTPS, and add its address to the API's `CORS_ORIGINS`.

## Project structure

```text
lib/
├── main.dart              App root: login or dashboard
├── core/                  API address, API client, errors
├── features/
│   ├── auth/              Admin key sign-in
│   ├── dashboard/         Totals and category breakdown
│   ├── items/             Item list and editor
│   ├── records/           Record list and editor
│   └── shell/             Navigation rail
└── widgets/               Shared loading, error and confirm widgets
```
