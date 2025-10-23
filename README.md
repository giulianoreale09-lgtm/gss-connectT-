# GSS Connect — iOS (SwiftUI) Starter

A SwiftUI starter app for a school community: real‑time chat (Supabase), timetable with local notifications, and a simple homework calendar. Design is iPhone‑first, clean and minimal. Footer line shows “developed by Giuliano”.

> **What this is:** A working starter you can open in Xcode and extend.
> **What this isn't:** A full APNs push backend. Timetable reminders use **local** notifications. Chat push requires an APNs provider (see “Push notifications”).

---

## Features
- Email/password sign‑up & login (Supabase Auth)
- Global “General” chat using Supabase Realtime (Postgres changes)
- Timetable (subject, teacher, room, start/end) + **local** notifications (e.g., 10 min before)
- Homework list with due dates & completion
- iOS look (SwiftUI), subtle haptics, focused, distraction‑free UI
- “developed by Giuliano” footer

## Tech stack
- **SwiftUI** (iOS 16+ recommended)
- **Supabase** (Auth, Postgres, Realtime, RLS)
- **UserNotifications** (local notifications)
- **GitHub** for repo/CI (optional lint workflow included)

---

## Quick start (15–30 min)
1. **Create Supabase project** at app.supabase.com.
2. In Supabase SQL editor, run `supabase/schema.sql` and then `supabase/policies.sql`.
3. In Supabase → Settings → API, copy **Project URL** and **anon key**.
4. **Xcode** → New iOS App “GSSConnect” (SwiftUI, Swift). iOS 16+.
5. Add Swift Package: **Supabase** (https://github.com/supabase-community/supabase-swift).
6. Add the files from `/ios` into your Xcode project.
7. In Xcode, add **Info.plist** keys:
   - `SUPABASE_URL` = your project URL
   - `SUPABASE_ANON_KEY` = your anon key
8. Capabilities → **Push Notifications** (for token registration) and **Background Modes** (Remote notifications). For local timetable notifications you only need **UserNotifications** permission.
9. Build & run on device.

### GitHub
```bash
git init
git remote add origin YOUR_REPO_URL.git
git add .
git commit -m "GSS Connect starter"
git push -u origin main
```

---

## Push notifications (optional for chat)
This starter ships with **local** notifications for classes. For real push on new chat messages:
- Create a small server (Supabase Edge Functions or your own) that listens for `INSERT` on `messages` and calls APNs using each recipient’s device token stored in `profiles.device_token`.
- Configure Apple Developer certificates/keys for APNs and upload to your backend.

---

## Ethical & legal notes (important)
- You’ll be handling student data. **Add a Privacy Policy** and **Terms**; get school/guardian consent. Follow **DSGVO/GDPR**. Store as little as possible.
- Never store or read plain passwords. Supabase Auth handles this.
- Only show user lists/admin views to privileged admins. App users should only see what they need (enforced by **RLS policies** included).

---

## Screens / Files
- `AuthView.swift`: sign up / sign in, email verification prompts
- `ChatView.swift`: live chat for a single room (“General”)
- `TimetableView.swift`: manage classes; schedules local notifications
- `HomeworkView.swift`: homework with due dates & completion
- `Design.swift`: typography, paddings, reusable controls
- `NotificationManager.swift`: permission + scheduling
- `SupabaseClient.swift`: reads URL/Key from Info.plist
- `Models.swift`: shared models

**Enjoy building — and keep students’ time healthy & purposeful.**
