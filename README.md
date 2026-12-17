# DentalDesk Pro — Dental Clinic Management SaaS (Clickable Prototype)

A polished, production-style front-end prototype for a multi-tenant dental clinic SaaS, built from `dental_clinic_management_saas_prd_v1.md` (source of truth) and `AI_WIREFRAME_BUILDER_PROMPT.md` (design/implementation spec).

**This is a mock-data wireframe, not a production system.** All patients, payments and stock are fictional Indian demo data stored only in the browser (`localStorage`). No real email, WhatsApp, SMS, payment gateway, or database is connected.

## Run locally

No build step and no dependencies — it is a single static `index.html`.

```powershell
# Option A: open directly
Start-Process .\index.html

# Option B: serve locally (recommended, avoids file:// quirks)
npx serve .
# then open the printed http://localhost:3000 URL in your browser
```

Start command: `npx serve .` → open `http://localhost:3000` in your browser.

To reset the demo dataset: Clinic Settings → *Reset demo data* (or the user menu).

## Deploy to Vercel

```powershell
npm i -g vercel   # once
vercel            # preview deployment
vercel --prod     # production deployment
```

Or import this folder in the Vercel dashboard. `vercel.json` serves `index.html` as a static site — no framework or build command is required. Theme choice (light default / dark) persists in `localStorage`.

## What is demonstrated

- **Four role previews** via the sidebar role switcher — Doctor, Receptionist, Clinic Admin, Franchise Admin — with permission-aware navigation and dashboards. Receptionist cost visibility is configurable (Team & Access / Settings) and hides amounts live.
- **Multi-branch + franchise hierarchy:** SaaS → Smile Dental Group → franchisees (Shah Dental LLP, Patel Dental LLP) → 4 branches, with a branch-context selector and a consolidated Franchise view. Franchise Admin sees aggregates by default; patient-level access is an explicit, off-by-default setting (O-03).
- **Patients:** searchable/filterable list, registration with duplicate-phone warning (duplicates allowed; patient ID is identity), 5 MB JPEG/PNG/WebP photo validation with preview, and a tabbed profile (Overview, Consultations, Treatments, Payments, Prescriptions, Timeline).
- **Clinical:** consultations linked to 0..many treatments, multiple simultaneous ongoing treatments, sessions, price-change history (old → new, reason, user), completion with outstanding balance retained.
- **Prescriptions:** medicine master, tablet quantity = time slots × days, tube/syrup size (Small/Medium/Large), and a printable preview in English, Hindi and Gujarati (sample translations — clinic must approve final templates).
- **Finance:** append-only payment ledger, multi-treatment payment allocation (proposed, O-07), partial payments, refunds as separate linked entries (originals never overwritten), discounts/waivers and write-offs as distinct concepts, and a treatment-wise revenue & outstanding report with totals, method/doctor/patient breakdowns and CSV export. Outstanding = agreed − discounts − (payments − refunds) − write-offs, reconciled across every screen.
- **Inventory:** products with pack/container vs unit counts, batch-wise purchases and expiry, container lifecycle (Unopened → In Use → Finished; opening never deducts the pack), configurable Manual/Automatic/Hybrid consumption at clinic and product level, movement ledger, low-stock/expiry alerts, purchase expenditure and current stock value.
- **Administration:** team & permission matrix, treatment/medicine masters (franchise templates + clinic-local), clinic settings (notification senders/channels, reminder time, expiry window, valuation basis), notifications log (queued demo only), and an audit log.

Open decisions from the PRD (O-01…O-17) are shown as labelled, changeable defaults — never silently presented as final policy.

## Production architecture (future — not in this prototype)

- **Database: MySQL only** (no other database engine). Model domains: organizations/franchisees/clinics/branches, users/roles/permissions, patients, consultations, treatments/sessions/price history, prescriptions, payments/payment_allocations/refunds/discounts/write-offs, inventory products/purchases/purchase_batches/containers/stock_movements, clinic_settings, notification jobs/history, audit_logs.
- API enforces tenant/branch scoping and RBAC server-side; financial and stock updates are transactional; financial/inventory history is append-only; patient photos live in secure object storage with only references in MySQL; timestamps stored consistently and displayed in the clinic timezone (INR initially, not hardcoded).

## Files

| File | Purpose |
|---|---|
| `index.html` | The complete clickable application (HTML + CSS + JS, mock data) |
| `vercel.json` | Static deployment configuration |
| `dental_clinic_management_saas_prd_v1.md` | Product requirements (source of truth) |
| `AI_WIREFRAME_BUILDER_PROMPT.md` | Wireframe builder specification |
