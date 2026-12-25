# Khmer Culture Admin

Admin dashboard for the Khmer Culture API. A Flutter web app for managing the content that the
Khmer Culture app and website show.

## Features

- **Sign in** with the admin key. The key is checked against the API and kept in memory only, so
  reloading the page signs you out.
- **Dashboard**: total items and records, with a breakdown by category.
- **Items**: the cultural items shown in the app and website. Search, filter by category, create,
  edit and delete. The editor fills in the right details template for each category, and shows
  the API's validation errors.
- **Records**: heritage records. Search, filter, page through, create, edit and delete.

## Requirements

- Flutter 3.38 or later
- The Khmer Culture API ([khmer-culture_api](https://github.com/EanglyEn/khmer-culture_api))
  running with an admin key (`ADMIN_API_KEY`)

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

Sign in with the API's admin key. When running the API locally, it is in
`admin.local.properties` in the API folder.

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
