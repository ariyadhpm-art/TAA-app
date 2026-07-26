# TA / تاء — Parent App

The parent mobile app (Flutter; Android first, iOS second). Answers one question
the moment it opens — **did my child arrive?** — and receives the day live.

Backend + web + the specs live in the companion repo:
**[ariyadhpm-art/TAA](https://github.com/ariyadhpm-art/TAA)**
(the `docs/` there — Architecture §5/§8/§10.1 and `TA_PRD_Parent.md` — are this
app's contract).

## Status: scaffold — needs a first Flutter build

This is a structured, reviewed starting point authored without a Flutter SDK.
First run:

```bash
flutter create . --platforms=android,ios --org iq.ta   # fills native scaffolding
flutter pub get
flutter analyze                                          # fix anything flagged
flutter test                                             # smoke test
```

Then run it against your local Supabase (see TAA/DEV.md for the backend):

```bash
flutter run \
  --dart-define=SUPABASE_URL=http://10.0.2.2:54321 \
  --dart-define=SUPABASE_ANON_KEY=<anon key from `supabase status`>
```

> Android emulator reaches your host's localhost via **`10.0.2.2`**, not `127.0.0.1`.
> Log in with a parent phone number that exists in the roster; dev seeds a school
> but no parents yet — create one via the admin roster import, or link a parent
> to a seeded pupil in Studio.

## What's here

- `lib/main.dart` — Supabase init (via `--dart-define`), Arabic-first RTL
- `lib/src/login_page.dart` — phone → OTP, Iraqi normalization, `shouldCreateUser:false`
- `lib/src/home_page.dart` — child tabs, Realtime subscription, live re-query
- `lib/src/status_card.dart` — the six-state status machine
- `lib/src/feed.dart` — typed feed cards (additive for Phase 2)

## Reviewed fixes already applied

`signInWithOtp(shouldCreateUser:false)` (no accounts/SMS for unregistered
numbers), realtime callback now actually re-queries `ChildDay`, school-local day
handling, explicit pupil column selects (qr_token is not client-readable). Full
changelog: `FIXES.md` in the [TAA](https://github.com/ariyadhpm-art/TAA) repo.
