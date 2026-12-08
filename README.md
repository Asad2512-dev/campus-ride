# campusride

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# campus-ride

## Parent module

CampusRide uses GetX, mock authentication and in-memory repositories. There is
no Supabase/backend integration, database migration, RLS, live GPS, remote
notification delivery or production authentication in this project.

### Working demo features

- Four compact role buttons, including Parent / Guardian, with role-specific routing.
- Parent Home, Track, Attendance, Alerts and Profile tabs.
- Jamie Rivera is linked to Alex Rivera and Maya Rivera through
  `ParentStudent(parentId, studentId, relationship)`. Both are assigned Bus #04,
  BZU–Cantt Shuttle, driven by Marcus Vance, with individual pickup/drop-off stops.
- Child-scoped transport, morning journey records, date filtering, pickup and
  drop-off timestamps, absences, unread alerts and mark-as-read.
- Driver Active Trip includes a student attendance roster with validated
  pickup → drop-off or absence transitions; it requires an active trip.
- Trip start/end, approaching-stop, delay and reported-incident demo alerts.
  Student notifications also read this shared event feed, with read state scoped
  to each recipient.
- Parent support tickets use the existing complaint model and status system.
  Admin → Management → Guardian Support Inbox can review, respond, resolve and
  publish announcements. Responses are visible in Parent support history.
- Student and Parent reuse the campus map painter. Parent route markers and bus
  progression derive from the assigned route/trip, with refresh, pan/zoom,
  recenter, offline and stale-signal controls.
- Mock repository guards restrict child queries and attendance/support writes
  by role; named transport routes enforce active role navigation.

### Defense walkthrough

1. Run `flutter run`, select **Parent — Guardian**, then **Continue as Demo Parent**.
2. Choose Alex or Maya in the linked child selector. Inspect transport, Track,
   Attendance and Alerts.
3. Open Profile, scroll down and choose **Logout • Return to demo roles**.
4. Select Driver. Open Active Trip, start the scheduled trip, then scroll below
   Route Progression to **Student attendance**.
5. Record **Picked Up** for Alex. Log out using Driver Home and enter Parent.
   Select Alex: Home, Attendance and Alerts reflect the pickup.
6. Switch to Driver again, record **Dropped Off**, and return to Parent.
   The timeline and notification feed show both events.
7. Parent → Profile → Help & support: choose a child/category, enter at least
   ten characters and submit.
8. Switch to Campus Admin → Management → Guardian Support Inbox. Update the
   ticket to Under Review or Resolved and enter an administrator response.
   Return to Parent support to see the response.
9. Driver **Advance to Next Stop**, **Report trip delay** and Report Route Issue
   generate additional demonstration alerts. Admin announcements use the same feed.

State survives logout, controller disposal and role switching **within the
running app process**. Restarting or hot restarting the app clears demo changes.
Use Driver's existing reset action to begin a new run; old attendance remains
in history under its original trip ID. No attendance history is invented.
The current assignment supports morning runs only. Historical records elsewhere
in the original app remain illustrative seed data.

### Limitations and security boundary

All identities, initial profiles, map geometry, telemetry, ETA and dispatch
operations are simulated. ETA is a simple stop-count estimate, only shown for an
active run with a usable simulated signal. Maps use OpenStreetMap tiles centered on Multan. Demo stop positions are
approximate and route lines join stops directly; they are not road routing or
turn-by-turn directions. Profile avatars use initials because no student photo
assets are supplied. Notification preferences are session-local; no push/SMS is
sent. In-app safety history remains visible regardless of preference.

The mock role and child guards are defense-demo restrictions, not server-side
security. A production deployment must replace mock authentication and enforce
parent-student authorization, read-only attendance and driver/admin write
permissions on its backend. No privileged credentials have been added.

### Implementation files

Created:
- `lib/data/models/parent_student.dart`: linked-child and journey models.
- `lib/data/repositories/demo_transport_store.dart`: shared guarded demo state.
- `lib/core/widgets/campus_map_canvas.dart`: extracted reusable map.
- `lib/features/parent/parent_controller.dart`: child selection and transport loading.
- `lib/features/parent/parent_shell_page.dart`: five Parent tabs.
- `lib/features/parent/parent_support_page.dart`: support form and ticket history.
- `lib/features/driver/screens/driver_attendance_panel.dart`: Driver attendance UI.
- `lib/features/admin/screens/admin_parent_support_page.dart`: support inbox and announcements.
- `test/parent_module_test.dart`: child isolation, attendance transitions, ticket
  responses, route restrictions, dropdown interaction, tabs and mobile/tablet layout.

Modified:
- Role and complaint models; mock auth, driver, student and admin repositories.
- App routes/pages and authentication routing; Welcome role selection.
- Driver controller and Active Trip screen; Admin binding and Management hub.
- Student tracking screen to use the shared map; this README.

### Validation

`flutter pub get`, Dart formatting, `flutter analyze`, `flutter test` and
`flutter build apk --debug` were run. Analysis passes without issues, all 72
tests pass, and the Android debug APK builds successfully. Parent viewport
coverage includes 320, 390 and 768 logical pixels; existing role tests are retained.

Eight screenshots captured from the Android emulator are stored in
`docs/screenshots/parent/`: role selection, dashboard after Driver pickup,
tracking, attendance after Driver drop-off, safety notifications, profile,
complaint submission and the Admin inbox containing that complaint.
They show simulated data, not a connected backend.

## Maps and Multan demo locations

All student, parent, driver and fleet map views use `flutter_map` with
OpenStreetMap raster tiles, pan/zoom, stop markers and simulated bus locations.
No Google Maps SDK, billing account or map API key is required. Google Fonts
is used only for typography. Internet access is required for basemap tiles.

Shared demo coordinates are in `lib/data/demo/multan_locations.dart`. Seed
routes include BZU–Cantt, Multan Airport Express and Old Multan Connector.
New stop names without catalog coordinates remain in the route list but are
not plotted; add their coordinates to the catalog to display them.

Maps display linked © OpenStreetMap contributors attribution. The public
tile service uses the application's user agent and flutter_map's default
caching. Its use must follow the [OpenStreetMap tile usage policy](https://operations.osmfoundation.org/policies/tiles/).
Demo locations and route distances/timings are illustrative, not official services.

After adding native Flutter plugins, stop the running application and run
`flutter run` again to rebuild the native host. Hot restart does not install
new iOS plugin code. The map attribution opens the external browser; when the
browser is unavailable, it shows a selectable copyright URL inside the app.
