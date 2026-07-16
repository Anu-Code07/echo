<p align="center">
  <img src="assets/branding/echo-app-icon.png" width="96" alt="Echo app icon" />
</p>

<h1 align="center">Echo</h1>

<p align="center">
  <strong>A feed that remembers you.</strong><br/>
  Capture life in the moment. Posts live for 24 hours — then Echo turns them into memories, chapters, and recaps.
</p>

<p align="center">
  <em>Like stories — but they become memories, not ghosts.</em>
</p>

---

## The idea

Most social feeds are built for scrolling. **Echo is built for remembering.**

- Post photos, videos, voice notes, and captions with mood + location
- Your feed is alive for **24 hours** — friends react, you relive the day
- When time’s up, moments **archive into your timeline** as memories
- Echo groups your life into **chapters**, **maps**, and **Wrapped-style recaps** — all from your data, no AI required

---

## Product tour

### Onboarding — a feed that remembers you

<p align="center">
  <img src="assets/screenshots/onboarding-feed.png" width="280" alt="Onboarding: 24h feed" />
</p>

Posts stay for 24 hours, then Echo turns them into chapters inside your timeline.

### Onboarding — stories, not screenshots

<p align="center">
  <img src="assets/screenshots/onboarding-chapters.png" width="280" alt="Onboarding: AI chapters" />
</p>

Echo groups moments into beautiful events, so your day becomes a biography.

### Today — your living feed

<p align="center">
  <img src="assets/screenshots/today-home.png" width="280" alt="Today home screen" />
</p>

- Personalized greeting + daily streak
- Stories ring with live highlights
- **Watch your moments** — full-screen reel viewer
- **Today's journal** — template recap of what you captured today

### Capture — snap your moment

<p align="center">
  <img src="assets/screenshots/capture.png" width="280" alt="Capture screen" />
</p>

Photo, video, or voice. Share to **Story** or **Feed**. Tag mood, caption, circles, and location.

### Moment viewer — react & relive

<p align="center">
  <img src="assets/screenshots/moment-viewer.png" width="280" alt="Full-screen moment viewer" />
</p>

Immersive reels-style playback with emoji reactions, countdown timer, and geo-tagged moments.

### Profile — your Echo hub

<p align="center">
  <img src="assets/screenshots/profile.png" width="280" alt="Profile screen" />
</p>

Connect with friends via QR, travel stats, relationships, and **Echo Wrapped** monthly recaps.

### Map — memories on a map

<p align="center">
  <img src="assets/screenshots/map.png" width="280" alt="Map screen" />
</p>

Feed posts with location show as pins. Watch your world fill in over time.

---

## Features

| Feature | What it does |
|--------|----------------|
| **24h Feed** | Active posts expire after 24 hours, then archive to memories |
| **Stories** | Ephemeral story ring — highlight when you post |
| **Capture** | Photo, video, voice + mood, caption, audience circles |
| **Location** | Auto GPS tagging on feed posts → map pins |
| **Reactions** | Emoji reactions from friends on live posts |
| **Daily Journal** | Template-based “today so far” on the home screen |
| **Echo Wrapped** | Monthly & weekly stats — top place, streak, mood, highlights |
| **Memory Chapters** | Rule-based album suggestions (same city within 48h) |
| **Connect** | QR scan to add friends |
| **Map** | Visualize where your moments happened |

### Echo Wrapped (code-only, no LLM)

Stats computed entirely from your posts and memories:

- Total captures (photos / videos / voice)
- Top city & most active day
- Longest posting streak
- Most-used mood & happiest day
- Distance traveled (from lat/lng)
- Top 5 highlights ranked by reactions
- Suggested trip/weekend chapters

---

## Tech stack

- **Flutter** — iOS, Android, macOS, web
- **Supabase** — Auth (Google), Postgres, Storage, RLS
- **BLoC** — Clean Architecture (`feature/data/domain/presentation`)
- **GoRouter** — Shell navigation with capture FAB

---

## Run locally

### 1. Prerequisites

- Flutter SDK `^3.9.2`
- Xcode (iOS) or Android Studio
- A [Supabase](https://supabase.com) project

### 2. Environment

Copy `.env.example` to `.env` and fill in:

```env
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-publishable-key
```

### 3. Database

```bash
supabase login
supabase link --project-ref <your-ref>
supabase db push
```

### 4. Install & run

```bash
flutter pub get
flutter run
```

**Release on a connected iPhone:**

```bash
flutter run --release -d <device-id>
```

---

## Project structure

```
lib/
├── core/           # Theme, router, config, shared widgets
├── features/
│   ├── auth/       # Onboarding, Google sign-in
│   ├── capture/    # Camera, upload, share flow
│   ├── today/      # Home feed, journal, reels viewer
│   ├── stories/    # Story ring & viewer
│   ├── feed/       # Posts, reactions, circles
│   ├── memories/   # Archived timeline & albums
│   ├── wrapped/    # Monthly/weekly recaps
│   ├── map/        # Location pins
│   ├── connect/    # QR friend connections
│   └── profile/    # User hub
└── main.dart
```

---

## Roadmap

- [ ] In-app slideshow recap (Ken Burns + crossfade)
- [ ] FFmpeg MP4 export for shareable “Echo Movie”
- [ ] Friends-you-posted-with-most stats
- [ ] Push notifications for reactions & streaks

---

<p align="center">
  Built by <a href="https://github.com/Anu-Code07">Anurag</a> · Echo v1
</p>
