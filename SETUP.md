# Prezzy — Backend & Integration Setup

The app builds and runs offline today. These steps wire up the secret-link
backend, reveal web page, Pro purchases, and Universal Links. Each needs an
account you provision; nothing here requires code changes beyond pasting keys.

## 1. Supabase

1. Create a project at supabase.com.
2. Run the schema: paste `supabase/migrations/0001_init.sql` into the SQL editor
   (or `supabase db push` with the CLI). This creates `groups` + `reveals` with
   RLS locked down (clients can't read either table directly).
3. Deploy the Edge Functions:
   ```
   supabase functions deploy create_draw
   supabase functions deploy reveal --no-verify-jwt
   ```
4. Set function secrets:
   ```
   supabase secrets set REVEAL_BASE_URL=https://<your-reveal-domain>
   supabase secrets set FREE_PARTICIPANT_CAP=8
   ```
5. In `Prezzy/AppConfig.swift`, replace `supabaseURL` and `supabaseAnonKey`
   (Settings → API). `isBackendConfigured` flips to true automatically.

## 2. Reveal web page (also hosts the Universal Link file)

1. Edit `web/index.html` — set `SUPABASE_FUNCTIONS_URL`
   (`https://<ref>.functions.supabase.co`) and `SUPABASE_ANON_KEY` (public, safe).
2. Deploy the `web/` folder to Cloudflare Pages / Netlify / Vercel on your reveal
   domain (e.g. `reveal.prezzy.app`). `_redirects` routes `/r/<token>` → the page.
3. Confirm `https://<domain>/.well-known/apple-app-site-association` serves the
   JSON with `Content-Type: application/json` and **no** redirect.

## 3. Universal Links (in Xcode)

1. Target → Signing & Capabilities → **+ Associated Domains**.
2. Add `applinks:<your-reveal-domain>`.
3. `web/.well-known/apple-app-site-association` already lists
   `GEKZN86RYS.com.whizbang.app.Prezzy` for path `/r/*`. Update if the team/bundle
   id changes.

   > Testing without Universal Links: the app also handles `prezzy://reveal?token=…`.
   > `xcrun simctl openurl <device> "prezzy://reveal?token=<token>"`.

## 4. RevenueCat (Pro)

1. Create a RevenueCat app; add the `pro` entitlement and a product
   (subscription or one-time — TBD) configured in App Store Connect.
2. Add the SDK in Xcode: File → Add Package Dependencies →
   `https://github.com/RevenueCat/purchases-ios`.
3. In `Prezzy/EntitlementStore.swift`, replace the stubbed `purchasePro()`,
   `restorePurchases()`, and add a `refresh()` reading
   `customerInfo.entitlements["pro"]?.isActive`. Configure
   `Purchases.configure(withAPIKey:)` at launch. The rest of the app already
   talks only to `EntitlementStore`.

## Open decisions
- Exact free participant cap (default 8 — set in `AppConfig` and the
  `FREE_PARTICIPANT_CAP` secret; keep them in sync).
- Pro = subscription vs one-time.
- Reveal domain + static host.
- Harden the cap server-side: verify `isPro` in `create_draw` via the RevenueCat
  REST API using `organiserId` (currently client-asserted).
