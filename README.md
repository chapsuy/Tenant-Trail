<div align="center">

<img src="tenant_trail/assets/images/app_icon.png" alt="Tenant Trail Logo" width="96" height="96" />

<h1>Tenant Trail</h1>

<p><strong>A shared record. A fair outcome.</strong></p>

<p>
  "I told you about the leak last month." &nbsp;&bull;&nbsp; "You never sent me a photo."<br />
  Sound familiar? <strong>Tenant Trail</strong> ends the he-said-she-said of rental repairs.
</p>

<p>
  Tenants snap a photo and log the problem. Landlords acknowledge it, propose a repair window, and mark it resolved.
  Every step is timestamped and saved in one shared trail that both sides can see, so nothing gets lost in a group chat
  and nobody has to argue about who said what.
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-Android-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter Android" />
  <img src="https://img.shields.io/badge/Dart-3.14-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart 3.14" />
  <img src="https://img.shields.io/badge/State-Riverpod%203-236138?style=flat-square" alt="Riverpod 3" />
  <img src="https://img.shields.io/badge/Backend-Supabase-3FCF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/Database-PostgreSQL%20%2B%20RLS-4169E1?style=flat-square&logo=postgresql&logoColor=white" alt="PostgreSQL + RLS" />
  <img src="https://img.shields.io/badge/Auth-Email%20%2B%20Google-EA4335?style=flat-square&logo=google&logoColor=white" alt="Email + Google Auth" />
</p>

<p>
  <a href="#install-via-apk-android">Install (APK)</a> &bull;
  <a href="#features">Features</a> &bull;
  <a href="#issue-lifecycle">Issue Lifecycle</a> &bull;
  <a href="#sdg-alignment">SDG Alignment</a> &bull;
  <a href="#architecture">Architecture</a> &bull;
  <a href="#tech-stack">Tech Stack</a> &bull;
  <a href="#getting-started-run-from-source">Getting Started</a> &bull;
  <a href="#project-structure">Project Structure</a>
</p>

</div>

---

<h2>Install via APK (Android)</h2>

<p>Just want to try the app? Install it directly on your Android phone, no coding required.</p>

<ol>
  <li>
    <strong>Download the APK</strong> from the
    <a href="https://github.com/chapsuy/Tenant-Trail/releases/latest">latest GitHub Release</a>
    (file name: <code>app-release.apk</code>). You can open that link on your phone, or download it on a computer and transfer it over.
  </li>
  <li>
    <strong>Allow installs from your browser or file manager.</strong> When Android asks, go to
    <em>Settings &rarr; Install unknown apps</em> and turn on <em>Allow from this source</em> for the app you used to download the file.
    (The exact wording varies by phone brand.)
  </li>
  <li>
    <strong>Open the downloaded file</strong> and tap <strong>Install</strong>. If Play Protect shows a warning, choose <em>Install anyway</em>, since the app is not distributed through the Play Store.
  </li>
  <li>
    <strong>Launch Tenant Trail</strong> and sign up as a <em>Landlord</em> or <em>Tenant</em>.
  </li>
</ol>

<blockquote>
  <strong>Note:</strong> The role you choose at sign-up is permanent for that account. To test both sides, use two accounts
  (for example, one landlord on one phone and one tenant on another). A tenant joins a unit using the 6-digit invite code the landlord generates.
</blockquote>

<details>
  <summary><strong>Build the APK yourself (Click to expand)</strong></summary>
  <br />

```bash
cd tenant_trail
flutter pub get

# Cloud Mode build (requires env.json, see "Getting Started")
flutter build apk --release --dart-define-from-file=env.json
```

  <p>
    The APK is created at <code>tenant_trail/build/app/outputs/flutter-apk/app-release.apk</code>.
    Config values are baked in at build time, so an APK built <em>without</em> <code>--dart-define-from-file</code> runs in offline <strong>Mock Mode</strong>.
  </p>
</details>

---

<h2>Features</h2>

<table>
  <thead>
    <tr>
      <th width="50%" align="left">Landlord Experience</th>
      <th width="50%" align="left">Tenant Experience</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td valign="top">
        <ul>
          <li><strong>Unit Management:</strong> Create, edit, and delete vacant rental units with address, unit number, and nickname, or remove an active tenant.</li>
          <li><strong>6-Digit Invite Codes:</strong> Generate, copy, and resend 7-day invite codes tied to a tenant's email.</li>
          <li><strong>Portfolio Dashboard:</strong> Track total units and open issues, filter units by issue status, and approve or decline pending requests right from Home.</li>
          <li><strong>Repair Workflow &amp; Logging:</strong> Log or draft unit issues, acknowledge or decline requests, propose repair windows, and mark in-progress repairs resolved.</li>
          <li><strong>Shared Evidence &amp; Exports:</strong> Review compressed issue photos, exchange live notes in Issue Details, and export issue records as PDF.</li>
        </ul>
      </td>
      <td valign="top">
        <ul>
          <li><strong>Invite Redemption:</strong> Join an assigned rental unit securely with a 6-digit invite code verified against your email.</li>
          <li><strong>Residence Dashboard:</strong> View assigned residence details, landlord info, recent activity, and open/resolved issue counts.</li>
          <li><strong>Log Issue &amp; Drafts:</strong> Capture or upload compressed photo evidence, save private drafts, and publish issues to the timeline.</li>
          <li><strong>Schedule Coordination:</strong> Confirm proposed repair windows or request a reschedule directly inside Issue Details.</li>
          <li><strong>Timeline &amp; Exports:</strong> Filter and search maintenance history, exchange live notes in Issue Details, and export printable PDF trails.</li>
        </ul>
      </td>
    </tr>
  </tbody>
</table>

<h3>Onboarding &amp; Account Security</h3>

<ul>
  <li><strong>Animated Launch &amp; Onboarding:</strong> Branded splash screen with a zoom-in logo transition into a 4-page onboarding carousel featuring a spring-physics liquid wave wipe and Hero branding glide into authentication.</li>
  <li><strong>Flexible Sign-In:</strong> Email/password authentication, Google Sign-In, Terms of Service &amp; Privacy Policy consent modal on sign-up, and password recovery via deep link (<code>tenanttrail://reset-password</code>).</li>
  <li><strong>Permanent Role Lock &amp; Auto-Routing:</strong> Role (<code>landlord</code> or <code>tenant</code>) is confirmed and locked at the database level; <code>AuthGate</code> automatically routes returning sessions to the proper shell or onboarding step.</li>
  <li><strong>Profile Controls:</strong> Edit display name (plus landlord bio), pick a profile photo, toggle push/email notification settings, leave an assigned unit (tenant), and sign out cleanly.</li>
</ul>

---

<h2>Issue Lifecycle</h2>

<p>
  Every status transition and repair schedule action is enforced through PostgreSQL RPC functions (never direct row updates from the UI) and automatically recorded in an immutable <code>issue_events</code> audit trail:
</p>

<div align="center">
  <table>
    <tr>
      <td align="center"><strong>1. Reported</strong><br /><sub>Tenant or Landlord publishes issue</sub></td>
      <td align="center">&rarr;</td>
      <td align="center"><strong>2. Acknowledged</strong> / <strong>Declined</strong><br /><sub>Landlord reviews pending request</sub></td>
      <td align="center">&rarr;</td>
      <td align="center"><strong>3. Scheduled</strong><br /><sub>Landlord proposes repair window</sub></td>
      <td align="center">&rarr;</td>
      <td align="center"><strong>4. In Progress</strong><br /><sub>Counterparty confirms schedule</sub></td>
      <td align="center">&rarr;</td>
      <td align="center"><strong>5. Resolved</strong><br /><sub>Landlord marks repair complete</sub></td>
    </tr>
  </table>
</div>

<p>
  <em>If the other party requests a reschedule during <strong>Scheduled</strong>, the status remains <code>scheduled</code> until a new time window is proposed and confirmed.</em>
</p>

---

<h2>SDG Alignment</h2>

<table>
  <tbody>
    <tr>
      <td width="136" align="center" valign="middle">
        <img src="tenant_trail/assets/images/sdg11.png" alt="SDG 11: Sustainable Cities and Communities" width="112" height="112" />
      </td>
      <td valign="middle">
        <p>
          <strong>SDG 11: Sustainable Cities and Communities</strong> &nbsp;&bull;&nbsp; <sub>Target 11.1: Safe &amp; Adequate Housing</sub><br />
          Home is more than four walls, and a fair fix for a leaky roof shouldn't depend on who has the better memory.
        </p>
        <ul>
          <li><strong>Safer Rental Homes:</strong> Photo-documented repair requests keep critical maintenance moving from report to resolution.</li>
          <li><strong>Shared Accountability:</strong> Immutable timestamped audit trails and exportable PDF records prevent disputes and lost messages.</li>
          <li><strong>Transparent Coordination:</strong> Structured repair windows and live notes help landlords and tenants maintain habitable living spaces.</li>
        </ul>
      </td>
    </tr>
  </tbody>
</table>

---

<h2>Architecture</h2>

<p>
  Tenant Trail separates server rules, app data access, and presentation into three clean layers and supports both an offline <strong>Mock Mode</strong> (default) and a live <strong>Cloud Mode</strong> (Supabase) switched via Dart defines:
</p>

<table>
  <thead>
    <tr>
      <th align="left">Layer</th>
      <th align="left">Location</th>
      <th align="left">Responsibility</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Server Side</strong></td>
      <td><code>tenant_trail/supabase/</code></td>
      <td>PostgreSQL migrations (<code>0000</code>&ndash;<code>0005</code>), Row Level Security (RLS) policies, private <code>issue-photos</code> Storage bucket, triggers, and RPC functions.</td>
    </tr>
    <tr>
      <td><strong>App Data Layer</strong></td>
      <td><code>tenant_trail/lib/backend/</code></td>
      <td><code>AppConfig</code>, data models &amp; enums, repository interfaces, parallel <code>mock/</code> and <code>supabase/</code> implementations, and Riverpod providers (no Flutter widgets).</td>
    </tr>
    <tr>
      <td><strong>Frontend UI</strong></td>
      <td><code>tenant_trail/lib/features/</code><br /><code>tenant_trail/lib/core/</code></td>
      <td>Screens, reusable widgets, theme tokens, and animations. Consumes only <code>backend/models/</code>, <code>backend/repositories/</code>, and <code>backend/providers.dart</code>.</td>
    </tr>
  </tbody>
</table>

---

<h2>Tech Stack</h2>

<table>
  <thead>
    <tr>
      <th align="left">Category</th>
      <th align="left">Tools &amp; Packages</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Framework &amp; Language</strong></td>
      <td>Flutter (Android target), Dart SDK <code>^3.14.0</code>, <code>material_ui ^1.1.0</code>, Manrope typography</td>
    </tr>
    <tr>
      <td><strong>State &amp; Dependency Injection</strong></td>
      <td><code>flutter_riverpod ^3.5.0</code> (Repository Pattern with Mock &amp; Supabase bindings)</td>
    </tr>
    <tr>
      <td><strong>Cloud Backend &amp; Auth</strong></td>
      <td><code>supabase_flutter ^2.18.3</code>, <code>google_sign_in ^7.2.0</code>, PostgreSQL RLS, Supabase Storage &amp; Realtime</td>
    </tr>
    <tr>
      <td><strong>Media &amp; Documents</strong></td>
      <td><code>camera ^0.12.2</code>, <code>image_picker ^1.2.4</code>, <code>flutter_image_compress ^2.5.1</code>, <code>pdf ^3.13.1</code>, <code>printing ^5.15.1</code></td>
    </tr>
  </tbody>
</table>

---

<h2>Getting Started (Run from Source)</h2>

<h3>Prerequisites</h3>

<ul>
  <li>Flutter SDK (with Dart <code>^3.14.0</code>)</li>
  <li>Android Studio / Android SDK and an Android device or emulator (with Google Play Services for Google Sign-In)</li>
  <li>A Supabase project (only required for Cloud Mode)</li>
</ul>

<h3>1. Install Dependencies</h3>

```bash
cd tenant_trail
flutter pub get
```

<h3>2. Run in Mock Mode (Offline / Local)</h3>

<p>Mock Mode is the default and runs completely offline using an in-memory seeded store:</p>

```bash
flutter run
```

<h3>3. Run in Cloud Mode (Supabase)</h3>

<p>Copy <code>tenant_trail/env.json.example</code> to <code>tenant_trail/env.json</code> (gitignored) and fill in your own credentials:</p>

```json
{
  "BACKEND_MODE": "cloud",
  "SUPABASE_URL": "https://your-project-id.supabase.co",
  "SUPABASE_ANON_KEY": "your-supabase-anon-or-publishable-key",
  "GOOGLE_WEB_CLIENT_ID": "your-google-web-client-id.apps.googleusercontent.com"
}
```

<p>Launch with <code>--dart-define-from-file</code>:</p>

```bash
flutter run --dart-define-from-file=env.json
```

<blockquote>
  <strong>Security:</strong> Never commit your real <code>env.json</code>. Only the placeholder template <code>env.json.example</code> belongs in the repository.
  Never put a Supabase <code>service_role</code> key in this file, because only the anon/publishable key is safe to ship inside an app (your data stays protected by Row Level Security).
</blockquote>

<details>
  <summary><strong>Supabase Setup &amp; Database Migrations (Click to expand)</strong></summary>
  <br />
  <p>Run the SQL migrations in <code>tenant_trail/supabase/migrations/</code> in order via the Supabase SQL Editor:</p>
  <ol>
    <li><code>0000_auth_units_invites_schema.sql</code> &mdash; <code>profiles</code> (auto-create &amp; role-lock triggers), <code>notification_settings</code>, <code>units</code>, <code>unit_members</code>, <code>invites</code>, RLS, and invite RPCs.</li>
    <li><code>0001_log_issue_schema.sql</code> &mdash; <code>issues</code>, <code>issue_photos</code>, ticket sequence, RLS, and private <code>issue-photos</code> storage policies.</li>
    <li><code>0002_profile_bio.sql</code> &mdash; adds nullable <code>bio</code> column to <code>profiles</code>.</li>
    <li><code>0003_issue_details.sql</code> &mdash; <code>issue_events</code>, <code>issue_notes</code>, <code>schedules</code>, status/schedule RPCs, and Realtime publication.</li>
    <li><code>0004_grants.sql</code> &mdash; table and sequence grants for authenticated users and <code>issue_notes</code> Realtime publication safeguard.</li>
    <li><code>0005_fix_rls_recursion.sql</code> &mdash; <code>SECURITY DEFINER</code> helpers removing cross-table RLS recursion.</li>
  </ol>
  <p><strong>Dashboard Auth Configuration:</strong></p>
  <ul>
    <li>Enable <strong>Email</strong> provider (and optionally <strong>Google</strong> provider with your Web Client ID and <em>Skip nonce checks</em> enabled for Android Credential Manager).</li>
    <li>Add <code>tenanttrail://reset-password</code> under <strong>Authentication &rarr; URL Configuration &rarr; Redirect URLs</strong> for password reset deep links.</li>
  </ul>
</details>

---

<h2>Project Structure</h2>

<details>
  <summary><strong>View Repository Layout (Click to expand)</strong></summary>

```text
Tenant-Trail/
├── README.md
└── tenant_trail/
    ├── android/                         # Android app config & manifest
    ├── assets/                          # App icons, onboarding artwork, Manrope fonts
    ├── env.json.example                 # Template for Cloud Mode dart-define config
    ├── pubspec.yaml
    ├── supabase/
    │   └── migrations/                  # Ordered SQL schema, RLS & RPC migrations (0000-0005)
    ├── lib/
    │   ├── main.dart                    # Cloud-only Supabase init, ProviderScope, Splash & AuthGate
    │   ├── backend/
    │   │   ├── config/                  # AppConfig (mock/cloud mode + env keys)
    │   │   ├── models/                  # Enums, UserProfile, Unit, Invite, Issue, Detail models
    │   │   ├── repositories/            # Abstract repository interfaces
    │   │   ├── data/
    │   │   │   ├── mock/                # MockStore + in-memory repositories
    │   │   │   └── supabase/            # Supabase client + cloud repositories
    │   │   └── providers.dart           # Riverpod providers & AuthDestination routing
    │   ├── core/
    │   │   ├── theme/                   # Shared colors & typography styles
    │   │   └── widgets/                 # TenantTrailBranding & AppBottomNav
    │   ├── dev/                         # Standalone preview entry points
    │   └── features/
    │       ├── splash/                  # AnimatedSplashScreen (zoom-in logo launch transition)
    │       ├── onboarding/              # 4-page WelcomeScreen & spring-physics FluidEdge
    │       ├── auth/                    # Auth, Choose Role, Landlord/Tenant Signup, Reset Password, Legal Docs
    │       ├── home/                    # Landlord & Tenant home dashboards
    │       ├── units/                   # Add New Unit flow
    │       ├── log_issue/               # Drafts, camera capture, compression & issue publishing
    │       ├── timeline/                # Filterable, searchable maintenance timeline
    │       ├── issue_details/           # History trail, photos, live notes, scheduling & PDF export
    │       ├── profile/                 # Landlord & Tenant profile & notification settings
    │       └── shell/                   # LandlordShell & TenantShell navigation wrappers
    └── test/                            # Unit & widget tests (onboarding, auth, legal, log issue, details)
```

</details>

---

<h2>Testing &amp; Build</h2>

```bash
cd tenant_trail

# Static analysis
flutter analyze

# Automated unit & widget test suite
flutter test

# Build release Android APK (Cloud Mode)
flutter build apk --release --dart-define-from-file=env.json
```

<div align="center">
  <br />
  <sub>Built with Flutter &amp; Supabase &mdash; Tenant Trail</sub>
</div>