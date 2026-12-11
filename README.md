# KAMESH FINANCE — Android + managed cloud starter

This project wraps the existing KAMESH FINANCE HTML/CSS/JavaScript app in an Android app using Capacitor. Supabase provides managed authentication and PostgreSQL cloud storage.

## Included fixes

- Local calendar dates are used instead of UTC date strings (avoids date shifting in India).
- Collection days use `ceil(total / daily)`; the final planned collection is reduced to the remaining balance.
- Excel export checks that its library loaded before calling it.
- Borrower validation rejects a total-to-collect amount below the amount given.
- Existing borrower/payment UI and PDF/Excel workflows are retained.

## 1. Create managed cloud backend

1. Create a project at https://supabase.com/.
2. In the Supabase SQL Editor, run all of `supabase/schema.sql`.
3. Open Project Settings → API and copy the **Project URL** and **anon/public key**.
4. Put them in `www/cloud-config.js`.
5. Never put the `service_role` key in this Android app or commit it to GitHub.
6. In Authentication settings, choose your sign-up/email-confirmation policy. If email confirmation is enabled, users must confirm their email before signing in.

## 2. Build Android APK

Install Node.js 20+ and Android Studio with Android SDK / build tools. On Windows, open PowerShell in this folder:

```powershell
npm install
npx cap add android
npx cap sync android
npx cap open android
```

In Android Studio, wait for Gradle sync, then choose **Build → Build Bundle(s) / APK(s) → Build APK(s)**. The debug APK is normally at:

`android/app/build/outputs/apk/debug/app-debug.apk`

For later web changes, run `npx cap sync android` again before rebuilding.

## 3. Data and privacy notes

- Borrower records and collection history sync to Supabase for the signed-in account. Row Level Security isolates each account's data.
- The app keeps a local browser-storage copy on the device. Cloud sync is queued after changes and retried when the connection returns; the first sign-in and initial cloud restore require internet access.
- Aadhaar front/back photos are **not uploaded** in this starter. They remain only in this device's local storage and therefore will not follow the account to a new phone. The existing local copy is not encrypted by this app; avoid storing real Aadhaar photos in this starter. A dedicated private-storage flow, access policy, encryption and consent process is required before enabling cloud photo storage.
- Do not treat this starter as production-ready financial software until you test restore, backup, device loss, account recovery, and all payment/edit/delete workflows with non-real sample data.
- External XLSX, jsPDF and Supabase browser libraries are currently loaded from CDNs, so those features require internet access. A production release should bundle and pin these dependencies locally.

## Cloud data model

Each authenticated Supabase user owns rows in `public.kf_borrowers`. A security-invoker RPC replaces that user's snapshot atomically. The app strips Aadhaar image fields before upload.
