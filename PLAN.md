# Unlabelled: build plan

A label-literacy app for people avoiding gluten and other allergens. You scan (or paste) an ingredient list, and it shows what's risky for *you*.

Legend: `[x]` done · `[ ]` to do. Work through the phases in order. Each item is meant to be one sitting.

---

## Phase 0: Foundations ✅
- [x] Flutter project, Android + iOS + web targets
- [x] Firebase project wired (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`)
- [x] Design system: theme, colours, leaf shapes, marker text, plates, cards, buttons, chips
- [x] Feature-first folders (`app/`, `core/`, `features/<feature>/{data,domain,application,presentation}`)
- [x] State with `provider` (`SessionController`, `HistoryController`)

## Phase 1: Accounts & onboarding ✅
- [x] Splash → welcome → sign up / sign in / forgot password (Firebase Auth, email + password)
- [x] `AuthGate` routes between signed-out, onboarding, home and error states
- [x] Onboarding: name, health condition, allergens to avoid, custom avoid words
- [x] Profile document `users/{uid}` + Firestore security rules (owner-only, key whitelist)
- [x] Edit profile, edit "what you avoid", sign out, delete account (re-auth + data wipe)

## Phase 2: Core decoder (offline, deterministic) ✅
- [x] Ingredient database with gluten aliases and 4 verdicts (contains / hidden / cross / usually fine)
- [x] Ingredient splitter (brackets, decimals, "Ingredients:" prefix)
- [x] "May contain" / cross-contamination detection
- [x] Keyword matching for 8 built-in allergens + custom avoid words (whole word, plurals)
- [x] Unit tests (`test/label_analyser_test.dart`)

## Phase 3: Scanning ✅ (fixed in this round)
- [x] Scan source sheet: camera, gallery, paste, sample labels
- [x] Review step: edit product name, food kind and ingredient text before decoding
- [x] Analysis animation → result screen → full breakdown → ingredient explainer
- [x] **Photo reading via Groq vision API** (replaces ML Kit, which wasn't linked on iOS)
  - `lib/features/scan/data/groq_label_reader.dart`: returns product name, ingredients and allergen statements as JSON
  - Key/model passed with `--dart-define=GROQ_API_KEY=…` (optional `GROQ_MODEL`, default `qwen/qwen3.8-27b`)
  - Friendly errors: no key, offline, timeout, bad key, rate limit, not a label
- [x] **Flag the user's allergens and avoid list** on every scan, per ingredient and overall
  - Allergen hit → red "Contains X" (avoid bucket)
  - Avoid-word hit → amber "Has X" (check bucket)
- [x] **Mark ingredients after scanning**: tap any ingredient → *Mark as allergen* / *Mark to avoid* / *Clear mark* (+ "What is this?")
  - New profile field `customAllergens` (separate from `customAvoid`)
  - Results and history re-check against your current lists straight away
- [x] **Save to history: yes/no** switch on the review screen (remembered for the session); unsaved results get a "Save" button

## Phase 4: History & saved ✅
- [x] Scans stored in `users/{uid}/scans`, re-derived on load (only inputs stored)
- [x] History list with safe / check / avoid filters, delete
- [x] Favourites ("Saved" screen)
- [x] Home stats (gluten flags found, false alarms calmed, safe finds)

## Phase 5: Learn & explore ✅
- [x] Explore hub
- [x] Ingredient glossary
- [x] Safe alternatives (with favourites)
- [x] Millets guide
- [x] Label-reading challenge (best score saved)

---

## Phase 6: Make scanning production-safe ⏭️ (next)
- [ ] **Deploy the updated Firestore rules** (`firebase deploy --only firestore:rules`). Needed for `customAllergens` to save.
- [ ] Move the Groq call behind a backend (Cloud Function / small server) so the API key isn't in the app binary
- [ ] Per-user rate limit / quota on label reads
- [ ] Show the photo-reading confidence: highlight words the model wasn't sure about on the review screen
- [ ] Retry button on read errors (instead of only a snackbar)
- [ ] Crop / rotate step before sending the photo
- [ ] Barcode scan → look up product (e.g. Open Food Facts) when there's no ingredient photo
- [ ] Web: allow gallery upload (preview with `Image.memory` instead of `Image.file`)

## Phase 7: Smarter detection
- [ ] Ask Groq to tag each ingredient with allergen categories (catches "casein" → dairy without a keyword), merged with local rules
- [ ] Non-English / Hindi labels (transliterate, then decode)
- [ ] "Okay for me" mark: let users silence a specific flag they know is fine
- [ ] Expand ingredient DB (E-numbers, regional names) + tests for each new alias
- [ ] Re-check saved scans when the ingredient DB updates, and show "changed since last scan"

## Phase 8: Product polish
- [ ] Share a result (image / text)
- [ ] Notifications: the toggle exists, but no tips/reminders are sent yet (FCM)
- [ ] Empty/error states for every list; offline banner
- [ ] Accessibility pass (screen reader labels, contrast, text scaling)
- [ ] Dark mode
- [ ] App icon, launch screen, store name ("unlablled" → "Unlabelled" label in AndroidManifest)
- [ ] Replace default README with setup instructions

## Phase 9: Quality & release
- [ ] Widget tests for scan flow (review → result → mark)
- [ ] Integration test with a fake `GroqLabelReader`
- [ ] Crashlytics + Analytics
- [ ] CI (analyze + test on every push)
- [ ] Privacy policy (mentions photos go to Groq), store listings
- [ ] Android release signing, iOS signing, TestFlight / internal testing

---

## Running locally

```bash
flutter pub get
flutter run --dart-define=GROQ_API_KEY=gsk_your_key_here
# optional: --dart-define=GROQ_MODEL=meta-llama/llama-4-scout-17b-16e-instruct
flutter test
```

Without a key, camera/gallery scanning shows "isn't set up yet". Paste and sample labels still work.
