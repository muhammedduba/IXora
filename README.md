# Ixora

Live dashboard for the Hexabitz **Jungfrau** board (4 NTC probes, on-board temperature and humidity, water switch) and its **Lemna** sensor modules (temperature, pressure, humidity, accelerometer, gyrometer, pitch/yaw/roll, RGB light).

Flutter 3.50 · Dart 3.14 · `material_ui` · Bloc/Cubit · GetIt · Dio · SignalR.

## Pages

| Page | What it does |
| --- | --- |
| Dashboard | Live NTC, board temperature/humidity, water switch, motor 1/2 and valve set points (valve locks while water is detected), Excel export |
| Lemnas | Pick a Lemna, blink its LED, live charts for every sensor, orientation tile, update firmware on all Lemnas, reset all, Excel export |
| Analysis | History for any sensor: period, step (minute → year), min/max/avg, line or bars, zoom and pan |
| Readings | Every reading as it arrives (Jungfrau or one Lemna), pause, export |
| Users | Search, add, edit, delete |
| Settings | Device IP change, server address, device clock sync |

When the Lemnas are taking a firmware update, Dashboard and Lemnas wait on a calm "updating" view and come back by themselves.

## Layout

```
lib/
  app/            app + router
  core/
    api/          ApiUrls (same paths as the .NET server), Dio client, IxoraApi
    live/         SignalR feed (/readsHub, RecieveData), LiveHub, firmware watch
    design/       colours, type, motion (curves, page route, Reveal, Pressable)
    widgets/      panels, buttons, fields, fluid slider, live/history charts, sheets, toasts
    models/ session/ export/ di/
  features/<page>/ one folder per page (page, cubit, widgets)
ixora_mock_server/  stand-in server: same /api requests + same SignalR hub, simulated data
```

## Run against the mock server

```bash
cd ixora_mock_server
dart run bin/server.dart --port 5000            # API + hub on http://localhost:5000
# or serve the built web app from the same server:
flutter build web --dart-define=IXORA_SERVER=http://localhost:5000   # from the repo root
dart run bin/server.dart --port 5000 --web ../build/web
```

Logins: `admin / Admin@2026`, `operator / Operator@2026`.

Server address order: `--dart-define=IXORA_SERVER`, then the address chosen in the app (sign-in screen or Settings), then `assets/text/url.txt`, then `http://localhost:5000`.

## Tests

```bash
flutter test                                   # app tests + live HTTP/SignalR test against the mock server
flutter test --update-goldens test/shots       # redraws the screenshots in test/shots/goldens
cd ixora_mock_server && dart test
```
