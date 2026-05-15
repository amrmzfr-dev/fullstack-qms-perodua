# Perodua QMS Mobile Prototype

Prototype Flutter app for customer queue registration and ticket tracking.

## Requirements

- Flutter SDK `>=3.0.0 <4.0.0`

## Run

1. `flutter pub get`
2. `flutter run`

## Notes

Prototype only: `ApiService` stubs currently throw `UnimplementedError`.
Connect to a running `queue-service` and set a valid P Circle Bearer token using `ApiService().setToken(...)` for end-to-end testing.
