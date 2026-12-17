# Prompt: Build a Client-Ready Dental Clinic Management SaaS Interface

**Attach and read the complete `dental_clinic_management_saas_prd_v1.md` file before starting.** The PRD is the source of truth for product scope, terminology, roles, workflows, franchise requirements, financial rules, and MySQL constraints. Read the full document, including its open decisions and wireframe acceptance criteria. Do not rely only on its title or summary.

## Your role

Act as a senior SaaS product designer, UX architect, and front-end engineer. Build a polished, realistic, clickable front-end prototype for a multi-tenant Dental Clinic Management SaaS. This is a client-facing product demonstration, not a static set of wireframes and not a collection of generic workflow diagrams.

The goal is to make the client feel that they are navigating a real, coherent clinic-management application. The interface should look like an actual production SaaS product with realistic information architecture, believable sample data, operational dashboards, detailed tables, patient records, treatment information, financial views, inventory states, settings, and contextual actions.

## 1. Product and architecture context

The application must visually represent:

- Independent dental clinics.
- Multi-branch clinic groups.
- Franchise networks with franchise brands, franchisees, clinics, and branches.
- Role-based access control (RBAC) with distinct role experiences and configurable permissions.
- Isolated organization, clinic, and branch data, with explicitly permissioned franchise-level reporting.
- A confirmed **MySQL** database requirement for the eventual production application. Do not use PostgreSQL in any technical notes, schema proposal, scaffolding, or future architecture assumption.

The wireframe itself does not need a live database. Use realistic mock data and client-side state. Keep the UI/data boundaries clean enough that a developer can later connect API endpoints and a MySQL-backed service without redesigning the whole application.

## 2. Visual direction and design system

### Theme

- **Light theme must be the default on first load.**
- Include a clearly visible light/dark mode toggle in the global header.
- Dark mode must be a complete, intentionally designed theme, not a simple black background inversion.
- Remember the user's theme selection during the browser session and preferably across reloads.

### Overall aesthetic

Create a calm, modern, premium healthcare SaaS interface. It should feel professional and reassuring without looking clinical, dated, overly decorative, or like a generic admin template.

Use:
- A restrained palette: warm/cool off-white page surfaces, white cards, dark navy/slate text, muted secondary text, and one consistent teal/emerald primary accent.
- Semantic status colours used consistently: green for healthy/completed, amber for attention/pending, red for overdue/critical, blue for informational/in-progress.
- A clean sans-serif type system with a clear hierarchy for page titles, section headings, table labels, body text, helper text, and metadata.
- A consistent spacing scale, card radius, border treatment, elevation, control heights, and icon style.
- One primary button style, one secondary button style, one quiet/tertiary style, and one destructive style. Use them consistently across all screens.
- Consistent form labels, required indicators, validation messages, placeholders, dropdowns, checkboxes, chips, tabs, filters, pagination, modals, and empty states.
- Clear visual hierarchy and comfortable whitespace. Dense data tables should remain readable.

Avoid:
- A typical workflow-only wireframe or step-by-step cards as the main application.
- Giant colourful KPI tiles, excessive gradients, random accent colours, inconsistent button shapes, mixed icon families, oversized headings, or excessive rounded elements.
- Different visual styling between modules.
- Decorative graphs that do not communicate a meaningful metric.
- Buttons that look active but do nothing.

## 3. Application shell and global navigation

Build a persistent SaaS application shell with:

- A left sidebar with product mark/name, organization/franchise context selector, grouped navigation, active page indication, and user help/support area.
- A top header with breadcrumb/page context, global search, notifications, theme toggle, and user profile/role menu.
- A clinic/branch context selector. For the franchise administrator preview, allow switching between consolidated franchise view and permitted branch context.
- Responsive behaviour for desktop, tablet, and mobile. Desktop is the primary client demonstration viewport.
- Persistent application chrome when navigating between modules. Do not make each screen look like a separate page template.

Suggested navigation groups:

**Overview**
- Dashboard

**Patient Care**
- Patients
- Consultations
- Treatments
- Prescriptions
- Follow-ups

**Finance**
- Payments & refunds
- Financial reports

**Inventory**
- Products & stock
- Purchases
- Container tracking
- Stock movement history
- Suppliers (may be marked as expanded scope)

**Administration**
- Team & access
- Treatment and medicine masters
- Clinic and branch settings
- Franchise / organization settings
- Notifications
- Audit log

Navigation visibility and available actions should change when the selected role changes. Provide a safe **demo role switcher** so a client can preview Doctor, Receptionist, Clinic Admin, and Franchise Admin experiences without a real authentication system.

## 4. Role-based experiences

Create visibly distinct dashboards and permission-aware navigation for:

### Doctor

- Clinical dashboard and permitted financial KPIs.
- Patient profile and history.
- Consultation creation.
- Multiple treatments linked to one consultation.
- Treatment sessions and progress notes.
- Treatment status and completion.
- Prescription creation and multilingual preview.
- Patient-level and treatment-level follow-ups.
- Treatment-wise value and outstanding information if permitted.

### Receptionist / Staff

- Operational dashboard focused on patient visits, registrations, follow-ups, payments, low stock, and tasks.
- Patient search and registration.
- Patient contact/profile details based on permissions.
- Payment collection and receipt access.
- Follow-up management.
- Inventory purchase, consumption, and container management according to assigned permissions.
- Do not expose doctor-only clinical functions by default.

### Clinic Admin

- Clinic-wide dashboard and reports.
- Patient, user, branch, master, inventory, financial, and configuration management.
- Configurable receptionist permissions.
- Refund, discount, write-off, price-adjustment, and inventory-correction controls according to permission/approval settings.
- Clinic-specific branding, notification, inventory, and workflow settings.

### Franchise Admin

- Franchise-level consolidated dashboard.
- Franchisee and branch overview.
- Branch-wise comparisons and authorized consolidated reports.
- Franchise-wide catalogue templates and settings where configured.
- Explicit privacy boundary: aggregate reporting by default; detailed patient-level clinical access must not be implied or granted automatically.

## 5. Required screens and realistic interface content

Build the screens below as part of one coherent application. Prioritize realistic, usable layouts over displaying every requirement as a paragraph.

### A. Dashboard

Doctor dashboard:
- Ongoing and completed treatments.
- Treatment value, net collections, and outstanding receivables.
- Upcoming/overdue follow-ups.
- Treatment-wise financial performance.
- Recent patient activity.
- Inventory alerts where permitted.

Receptionist dashboard:
- Today's visits.
- New patient registrations.
- Follow-ups due.
- Payments collected today.
- Patients with pending payments (only if permitted).
- Low-stock products and inventory update reminder.
- Quick actions for register patient, search patient, record payment, update inventory, and view follow-ups.

Clinic admin dashboard:
- Patients, staff, treatments, treatment value, collections, outstanding, discounts, refunds, inventory purchase expenditure, current stock value, low stock, expiry alerts, and audit activity.

Franchise dashboard:
- Franchisees, branches, consolidated patient/visit activity, treatment value, net collections, outstanding balances, and branch comparisons.
- Only show data within granted scope.

All dashboards default to the current month and provide date filters. Every KPI must use a clear label and sensible definition. Use simple readable charts and compact tables.

### B. Patient management

Patient listing:
- Search by patient ID, name, or phone number.
- Filters for status, follow-up, and outstanding balance.
- Patient name/avatar, patient ID, phone, last visit, next follow-up, outstanding amount, and status.
- Duplicate phone numbers are allowed. Do not treat phone number as a unique identity. Show a possible-duplicate review warning during registration rather than blocking save.

Patient registration form:
- Patient name (required).
- Phone number (required).
- WhatsApp number (optional).
- “Same as phone number” checkbox.
- Email (required).
- Address (optional).
- City (required).
- Optional patient photograph using camera/upload affordance.
- Maximum image size 5 MB; initial formats JPEG, PNG, and WebP.
- Preview image before save and allow replace/remove affordances.
- Clearly explain that the UI validation is a prototype; production must validate uploads server-side and use secure file/object storage.

Patient profile:
- Patient identity and contact card with photo/avatar.
- Prominent outstanding balance, active treatment count, last visit, and next follow-up.
- Tabs/sections for Overview, Consultations, Treatments, Payments, Prescriptions, Attachments, and Activity Timeline.
- Show multiple ongoing treatments and their values, amounts collected, and balances.
- Include contextual actions such as New Consultation, Add Treatment, Record Payment, and Schedule Follow-up.

### C. Consultation and treatment management

Consultation form:
- Patient, consultation date, consulting doctor, patient complaints, and doctor suggestions.
- One consultation can have zero, one, or multiple treatments.

Treatment master:
- Searchable treatment dropdown.
- Add-new treatment action, subject to permissions.
- Active/inactive state and organization/franchise/clinic scope.

Add treatment:
- Patient and consultation.
- Treatment name.
- Agreed treatment amount.
- Whether treatment starts today.
- If started today, capture what work was performed today.
- Treating doctor and branch.

Treatment status options:
- Planned, Ongoing, On Hold, Completed, Cancelled.

Treatment session:
- Session date, work performed, doctor, prescriptions, and related inventory consumption.
- Show existing ongoing treatments when a patient returns, with a clear action to continue a treatment or start another.
- A patient can have multiple ongoing treatments.

Pricing and completion:
- Show original/agreed value and pricing history.
- Price changes must have old value, new value, reason, effective date, and user.
- Discounts/waivers must be distinct from price changes.
- A treatment can be marked completed with an outstanding amount remaining.
- Show treatment value, paid, discount/waiver, and outstanding amount as separate values.

### D. Prescription management

Medicine master:
- Searchable medicine catalogue.
- Medicine type: Tablet, Tube, Syrup.
- Add-new medicine affordance with permissions.

Prescription composer:
- Patient and related treatment/session.
- Medicine selection.
- Morning, afternoon, and night checkboxes.
- Duration in days.
- Tablet quantity auto-calculation based on selected time slots × days.
- For tubes and syrups, size choice only: Small, Medium, Large.
- Special instructions.

Prescription print preview:
- English, Hindi, and Gujarati language selector.
- Patient-friendly timing and duration instructions.
- Clinic branding, patient details, medicine name, schedule, duration, quantity/size, and doctor details.
- Make it clear that translation content in a prototype is sample/placeholder text until reviewed by the clinic.

### E. Follow-ups and notifications

- Separate patient-level and treatment-level follow-ups.
- Number + unit selector (positive number; Days / Months / Years).
- Calculated follow-up date.
- Due, upcoming, overdue, completed, rescheduled, and cancelled statuses.
- Doctor can create/review clinical follow-ups; receptionist can manage operational follow-up lists within permission.
- Notification settings UI for email, WhatsApp, and SMS/text as configured by each clinic.
- Show delivery history/status as a prototype representation only; do not claim real messages are sent.

### F. Payments and financial records

Payment collection:
- Cash, UPI, card, and bank transfer.
- Partial payments and multiple payments per treatment.
- Transaction/reference number where relevant.
- Receipt number and printable receipt affordance.
- Payment allocation to treatment(s); show how one patient payment may be split across treatments as a proposed supported interaction.

Refunds:
- Full and partial refunds.
- Refund must be represented separately and linked to the original payment.
- Capture amount, method, reason, date, and user.
- Do not delete or overwrite the original payment.

Financial definitions must be explicit:
- Treatment value/agreed value.
- Net collections = payments received less refunds for the selected payment-date period.
- Outstanding receivable.
- Discounts and waivers.

Treatment-wise financial report:
- Treatment type/name.
- Number of treatments.
- Treatment value.
- Discounts/waivers.
- Net amount due.
- Net collections.
- Outstanding amount.
- Filters by date range, branch, doctor, treatment, and status where permitted.

Other reports:
- Patient-wise outstanding.
- Collections by payment method and date.
- Refunds and discounts.
- Doctor-wise performance.
- Monthly financial summary.
- CSV/Excel export affordance.

### G. Inventory management

Products & stock:
- Product name, count, packing type (Box/Packet), quantity per pack, UOM, purchase price, batch expiry, and reorder threshold.
- Display count of packs/containers separately from quantity inside each pack.
- Show low-stock status and expiry alerts.

Purchases:
- Existing product selection with prefilled details or add-new product.
- Count purchased, pack type, quantity per pack, UOM, purchase price, MRP if shown, supplier, purchase date, expiry, branch, and invoice reference.
- Every purchase creates a distinct batch with its own expiry date and purchase cost.

Container tracking – particularly important:
- Each container has a serial/sequence number within a purchase batch.
- Container states: Unopened, In Use, Finished.
- “Start Using Next Container” changes the next available container to In Use.
- “Mark Current Container as Finished” closes it.
- Opening a container must NOT deduct the entire container quantity.
- Distinguish container state from actual unit consumption.
- Default to one active container per product, but show that concurrent containers can be configurable.
- Show who opened/finished the container and timestamps.

Consumption configuration:
- Manual, Automatic, and Hybrid modes.
- Clinic-wide defaults with product-level settings and treatment-to-product mappings.
- Make the effective rule understandable to staff.
- Avoid double deduction when manual and automatic usage are both configured.

Inventory reporting:
- Purchase expenditure for selected period.
- Current stock value.
- Batch-wise expiry and stock movement history.
- Clearly mark the valuation basis as illustrative if FIFO/weighted average remains unconfirmed.

### H. Administration and franchise settings

- Team & role management.
- Permission matrix with View, Create, Edit, Approve, Refund, Export, Print, etc.
- Scope-aware assignments at organization, franchisee, clinic, and branch levels.
- Clinic profile, logo/branding, timezone/currency, notification sender configuration, follow-up settings, inventory reminder time, low-stock threshold, expiry warning period, and consumption mode.
- Franchise organization hierarchy: Franchise Brand → Franchisees → Clinics/Branches.
- Franchise reporting and centrally managed catalogue template options.
- Audit log with actor, timestamp, action, record, scope, and status.

## 6. Interaction requirements

The prototype must be clickable and should behave like an application, not just a picture.

Implement where practical:
- Navigation between all main modules without a full page reload where the chosen framework supports it.
- Search and filter interactions.
- Patient registration modal/page with validation, possible duplicate warning, and photo size/type check.
- Patient profile tabs.
- Consultation creation.
- Adding a treatment and displaying it in the relevant list/profile.
- Adding a treatment session.
- Payment capture and a separate refund interaction.
- Follow-up creation and status update.
- Prescription creation and language preview.
- Product/purchase creation.
- Container lifecycle: Unopened → In Use → Finished.
- Role switching and permission-aware navigation.
- Theme switching.
- Toast feedback, empty states, confirmation dialogs, and inline validation.

Use mock/local data only. Do not claim that real email, WhatsApp, SMS, payment gateways, backups, or production API operations are working. Make prototype-only interactions clear.

## 7. Sample data and content quality

Use realistic fictional Indian clinic data and INR currency, such as:
- Clinic/franchise group with multiple branches.
- Fictional patient names, Indian phone number formats, and Ahmedabad/Gujarat locations.
- RCT, Dental Scaling, Dental Crown, Extraction, Whitening, and other dental treatments.
- Cash, UPI, card, and bank transfer.
- Syringe boxes, gloves, dental impression material, anaesthetic cartridges, and similar inventory items.
- Realistic payment amounts, outstanding balances, expiry dates, and low-stock thresholds.

All sample figures must reconcile logically. For each treatment, outstanding must be consistent with agreed amount, discounts/waivers, allocated payments, and refunds. Label all records as fictional/demo data where appropriate.

## 8. Technical / delivery expectations

- Prefer a deployable Next.js/React front end if the platform supports it; otherwise use the platform's best supported front-end framework.
- The prototype should be deployable to Vercel.
- Keep components reusable: buttons, form controls, status badges, cards, tables, filters, modals, navigation, tabs, and charts.
- Keep one coherent design-token system for both light and dark themes.
- Avoid unnecessary dependencies and avoid embedding credentials or secrets.
- Use clear mock-data modules and separate UI components from business presentation logic.
- Do not implement a real database connection for the wireframe. When documenting the future production data layer, specify **MySQL only**.
- Do not introduce PostgreSQL.
- Include a short README with local run instructions and Vercel deployment steps.
- Ensure there are no broken links, dead controls, missing pages, console errors, or horizontal overflow at normal desktop/tablet sizes.

## 9. Open decisions – do not silently invent final business policy

The PRD includes unresolved decisions. For the prototype, use clearly labelled sensible defaults and keep them easy to change:

- Cross-branch patient search: default off; explicit permission required.
- Franchise patient-level access: aggregate reporting by default.
- Franchise master catalogues: central templates with local overrides as a configurable proposal.
- Branch stock transfers: show as future/placeholder unless client confirms.
- Exact remaining quantity in an opened container: show container lifecycle now; make detailed unit balance an optional configuration/pending decision.
- Multiple containers in use: one active by default, configurable.
- Payment split across multiple treatments: show as supported by payment allocation, marked as proposed until client confirms.
- Inventory valuation: label FIFO/weighted average as pending; do not present a made-up accounting policy as approved.
- Tax/GST invoice rules, privacy/consent retention, refund approvals, and medicine size definitions: show as configuration placeholders or open decisions.

## 10. Final acceptance criteria

Before presenting the work, verify that:

1. The initial load opens in a polished light theme.
2. The dark-mode toggle works across every screen and preserves visual consistency.
3. Navigation, buttons, table actions, tabs, filters, modals, and forms use consistent styling and terminology.
4. The application feels like one real SaaS product rather than a set of disconnected workflow screens.
5. The Doctor, Receptionist, Clinic Admin, and Franchise Admin previews each have relevant dashboards and navigation.
6. A patient can be registered with duplicate phone numbers permitted and a 5 MB photo validation affordance.
7. A consultation can support multiple treatments.
8. Treatment sessions, price history, discounts, payments, refunds, and outstanding balances are shown as separate concepts.
9. Prescription preview supports English, Hindi, and Gujarati states.
10. Inventory batches, container states, and configurable consumption are represented correctly; opening a container does not deduct a full pack.
11. Treatment-wise revenue and outstanding reports are present.
12. Franchise hierarchy and permission-controlled consolidated reporting are represented.
13. The application is responsive and can be deployed to Vercel.
14. The README distinguishes the mock wireframe from the future production system, whose required database is MySQL.

**Deliver the complete clickable prototype, not just screenshots, mockups, or a proposed screen list.**
