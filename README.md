# BOB MEDIA — Official Website & Phase 2 Demo Portal

Responsive website for **BOB MEDIA** (Shaniwar Peth, Pune 411 030, Maharashtra, India) showcasing **Graphic Designing, Printing, Event Management & Digital Marketing**, complete with brand assets, interactive enquiry flow, simulated admin dashboard, and Supabase Phase 2 SQL schema.

> **Important Note:** The live website currently runs in **Phase 2 Demo Mode** using browser `localStorage` and `sessionStorage`. No real backend database or email credentials are included. Replace placeholder values with real **Supabase** and **Resend** credentials before production use, and remove any demo login helper/password before public production deployment.

---

## Repository Structure

```text
.
├── index.html                           # Main responsive website + Admin Portal preview
├── .nojekyll                            # Disables Jekyll processing on GitHub Pages
├── .gitignore                           # Excludes secrets and OS temp files
├── .env.example                         # Illustrative environment variable template
├── README.md                            # Deployment & Phase 2 setup guide
├── assets/                              # Official BOB MEDIA logo, banner & portfolio artwork
│   ├── bob-logo-square.jpg
│   ├── bob-brand-banner.jpg
│   ├── bob-visiting-card.jpg
│   ├── bob-graphic-design.jpg
│   ├── bob-marathi-services.jpg
│   ├── bob-digital-marketing.jpg        # Phone typo fixed (8308956644)
│   ├── bob-independence-day.jpg
│   ├── bob-makar-sankranti.jpg
│   └── bob-social-badge.jpg
└── supabase/
    └── migrations/
        └── 001_phase2_schema.sql        # 6-table PostgreSQL schema, indexes & RLS policies
```

---

## Deploy to GitHub Pages (Free HTTPS)

1. **Create a new GitHub repository** (e.g., `bob-media-website`).
2. **Upload or push** all files in this folder to the `main` branch:
   ```bash
   git init
   git add .
   git commit -m "Initial commit: BOB MEDIA website and Phase 2 assets"
   git branch -M main
   git remote add origin https://github.com/<your-username>/<your-repo>.git
   git push -u origin main
   ```
   *(Or drag-and-drop all files via GitHub's **Add file → Upload files** web UI.)*
3. Open **Repository → Settings → Pages**.
4. Under **Build and deployment**, select:
   - **Source:** `Deploy from a branch`
   - **Branch:** `main` / `/ (root)`
5. Click **Save**. Your site will go live over HTTPS at `https://<your-username>.github.io/<your-repo>/`.

You can also deploy this exact repository to **Netlify**, **Vercel**, **Cloudflare Pages**, or connect it as the static frontend reference in **Lovable**.

---

## Production Checklist (Before Going Live)

1. Run `supabase/migrations/001_phase2_schema.sql` in your **Supabase SQL Editor** (`ap-south-1` / Mumbai region if available).
2. Create the **`portfolio-images`** Storage bucket (admin upload only, public read for active images).
3. Create the single administrator account securely inside **Supabase Auth** (keep public registration disabled).
4. Remove the local demo login hint/credentials from frontend code when wiring real Supabase Auth.
5. Configure **Resend** via Supabase Edge Functions with a verified sender domain and real `RESEND_API_KEY`.
6. Keep `.env` out of Git (never commit live API keys or passwords).

---

## Business Details

- **Business Name:** BOB MEDIA
- **Owner:** Shubham Marne
- **Tagline:** *तुमच्या कल्पनेला आमच्या कलेचा स्पर्श*
- **Mobile:** +91 8308956644
- **Email:** bobmedia6644@gmail.com
- **Address:** 373, Shaniwar Peth, "Dhanlaxmi", A Wing, S.No. 7, Opp. Kanya Shala, Pune 411 030, Maharashtra, India
- **Social:** Facebook `bobmedia` | Instagram `@bob_marne_6644`
