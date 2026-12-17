# Dental Clinic Management SaaS — Product Requirements Document

**Document version:** 1.0  
**Prepared:** 15 December 2026  
**Status:** Requirements baseline for wireframe design  
**Database:** MySQL (confirmed requirement)  
**Initial prototype hosting:** Vercel (planned)  

---

## 1. Product Overview

Build a multi-tenant Dental Clinic Management SaaS platform for independent dental clinics, multi-branch clinic groups, and franchise networks. The platform will manage the patient lifecycle, consultations, treatments, prescriptions, payments, inventory, follow-ups, notifications, dashboards, and administrative configuration.

The application must use role-based access control (RBAC), support configurable clinic workflows, and maintain strong separation of data between organizations. It must also support franchise structures in which a franchisor or franchise group may have multiple franchisees and clinics/branches, subject to configurable access and reporting permissions.

### 1.1 Product goals

1. Make patient registration and retrieval quick for reception staff.
2. Give doctors a clear clinical workflow for consultations, multiple treatments, sessions, and prescriptions.
3. Track treatment pricing, payments, refunds, discounts, and outstanding balances accurately.
4. Support inventory purchases, batches, expiry dates, container opening/closure, and configurable consumption methods.
5. Give doctors, receptionists, clinic administrators, and franchise-level administrators the information appropriate to their roles.
6. Support clinic-specific settings while allowing franchise-level standards where required.
7. Provide an extensible foundation for email, WhatsApp, and other patient notifications.

### 1.2 Product principles

- **Tenant isolation:** A user must only access data permitted by their organization, clinic, branch, and role.
- **Configurable operations:** Inventory, permissions, notifications, and selected workflows must be configurable instead of hardcoded for one clinic.
- **Auditable records:** Important clinical, financial, access, and inventory changes must be attributable to a user and timestamp.
- **Financial integrity:** Payments, refunds, discounts, and price changes must be represented as traceable records. Do not silently overwrite or delete financial history.
- **Clinical history:** Consultations, treatment sessions, prescriptions, and follow-ups must be retained as a patient history.
- **Responsive usability:** The interface should work on desktop and tablet, with key receptionist workflows usable on mobile.

---

## 2. Organization, Franchise, Branch, and Tenant Model

### 2.1 Required operating models

The SaaS must support:

1. **Standalone clinic:** An independent clinic uses the platform without belonging to a franchise.
2. **Multi-branch clinic group:** One clinic organization operates multiple branches.
3. **Franchise network:** A franchisor/franchise brand has multiple franchisees; each franchisee may operate one or more clinics/branches.

### 2.2 Proposed logical hierarchy

`SaaS Platform → Organization / Franchise Brand → Franchisee or Clinic Account → Clinic / Branch`

A standalone clinic may have an organization account without a parent franchise brand. A franchisee may have one or more branches.

### 2.3 Data isolation and access

- Every tenant-owned record must be associated with the appropriate organization and clinic/branch scope.
- Patient, clinical, financial, and inventory data must not be exposed across unrelated organizations.
- Franchise-level access must be explicitly permissioned; franchise ownership must not automatically grant unrestricted access to all patient-level clinical data.
- A user may be assigned to one or more branches, subject to role and permission configuration.
- The system should support consolidated reports at franchise or organization level where authorized.

### 2.4 Franchise capabilities to support in the architecture

- Franchise/organization profile and branding.
- Franchise-level and clinic-level user administration.
- Multiple franchisees and multiple branches.
- Branch-wise and consolidated dashboards/reports.
- Shared master templates (for example, treatment or medicine catalogues) with the ability to define local availability or overrides, subject to configuration.
- Clinic-specific settings for inventory, notifications, permissions, and workflows.

**Franchise policy decisions still to be confirmed:** whether patients can be searched across branches; whether treatment/medicine masters are centrally controlled or locally editable; what patient-level information the franchisor can view; and whether inventory can be transferred between branches.

---

## 3. Users, Roles, and RBAC

### 3.1 Initial roles

| Role | Primary responsibilities | Default access direction |
|---|---|---|
| Platform Administrator | Operates the SaaS platform and manages tenant-level administration | Platform-level access, not ordinary clinic operations |
| Franchise Owner / Franchise Admin | Manages franchise organization, franchisees, branches, policies, and permitted consolidated reports | Franchise scope, based on explicit permissions |
| Clinic Admin | Manages a clinic/branch, users, settings, masters, reports, and operational configuration | Full access within assigned clinic scope |
| Doctor | Manages consultations, treatments, treatment sessions, prescriptions, and clinical follow-ups | Clinical access within assigned clinic/branch; financial access configurable |
| Receptionist / Staff | Registers patients, manages patient logistics, payments, follow-ups, and inventory operations as permitted | Operational access configurable by clinic admin |

The product may permit custom roles in a later release. The initial implementation should use permissions that can be assigned to roles rather than hardcoding access solely by role name.

### 3.2 RBAC requirements

- Enforce permissions in backend/API operations as well as in the UI.
- Configure permissions for view, create, edit, delete/void, approve, export, and print actions where relevant.
- Scope permissions by platform, franchise/organization, clinic, and branch.
- Allow clinic admins to configure receptionist permissions, including visibility of treatment costs and outstanding balances.
- Restrict sensitive operations such as refunds, discounts, price adjustments, inventory corrections, and access to clinical records.
- Maintain audit history for permission and role changes.

### 3.3 Initial role-screen access proposal

| Screen / Operation | Doctor | Receptionist | Clinic Admin | Franchise Admin |
|---|---:|---:|---:|---:|
| Patient registration | Optional | Yes | Yes | Configurable |
| Patient profile | Yes | Configurable | Yes | Configurable, subject to privacy policy |
| Consultation entry | Yes | No / view only if allowed | Yes | Normally aggregate/limited |
| Add/edit treatment | Yes | No / view only if allowed | Yes | Normally aggregate/limited |
| Treatment session | Yes | No / view only if allowed | Yes | Normally aggregate/limited |
| Prescription | Yes | View/print if allowed | Yes | Normally aggregate/limited |
| Payment collection | Configurable | Yes | Yes | Aggregate reporting, if authorized |
| Refund / discount approval | Configurable | Configurable | Yes | Policy-dependent |
| Inventory purchase/consumption | Configurable | Configurable | Yes | Branch/aggregate access, if authorized |
| Masters and clinic settings | Limited | No | Yes | Franchise templates/settings, if enabled |
| User and role management | No | No | Clinic users | Franchise users and assignments |
| Reports | Clinical/financial as permitted | Operational as permitted | Clinic-wide | Consolidated and branch reports as permitted |

This is a starting access matrix, not a final permission specification. Exact permissions must be configurable.

---

## 4. Patient Management

### 4.1 Patient registration form

| Field | Input | Required | Notes |
|---|---|---:|---|
| Patient ID | System-generated | Yes | Unique within the agreed tenant scope; displayable/searchable |
| Patient Name | Text | Yes |  |
| Phone Number | Phone input | Yes | Duplicate phone numbers are allowed |
| WhatsApp Number | Phone input | No | Can be same as or different from phone number |
| Same as Phone Number | Checkbox | — | When checked, copy phone number to WhatsApp number |
| Email | Email input | Yes |  |
| Address | Multiline text | No |  |
| City | Text or searchable selector | Yes |  |
| Patient Photograph | Camera capture or image upload | No | Maximum file size: 5 MB |

### 4.2 Patient photograph requirements

- Allow camera capture on supported devices and upload of an existing image.
- Show a preview before saving.
- Allow replacing or removing the image, subject to permissions.
- Maximum uploaded image size is 5 MB.
- Initial accepted formats: JPEG, PNG, and WebP.
- Validate file type and size on both client and server.
- Store the image in secure file/object storage; store only its reference and metadata in MySQL.

### 4.3 Duplicate patient handling

- Phone number must not be a unique database constraint.
- When a matching phone number is entered, show a possible-duplicate warning and allow staff to review existing patient records.
- Do not automatically merge patient records.
- Patient ID remains the primary system identifier.

### 4.4 Patient profile

The patient profile is the central workspace for patient-related activity. It should include:

1. Patient details and photograph.
2. Consultation history.
3. Ongoing, on-hold, completed, and cancelled treatments.
4. Treatment session history.
5. Payments, refunds, discounts, and outstanding balances.
6. Prescriptions and printable copies.
7. Patient-level and treatment-level follow-ups.
8. Attachments/documents, when enabled.
9. Chronological patient timeline/activity history.

Prominent profile information should include patient ID, name, contact information, outstanding balance, number of ongoing treatments, last consultation date, and next follow-up date.

### 4.5 Patient search

Search patients by patient ID, name, phone number, and other permitted fields. Search results must respect tenant and branch access rules. Duplicate phone numbers must return multiple matching patient records where applicable.

---

## 5. Consultation Management

### 5.1 Consultation entry form

| Field | Input | Required | Notes |
|---|---|---:|---|
| Patient | Select existing patient | Yes | Usually opened from the patient profile |
| Consultation Date | Date/time | Yes | Default to current date/time |
| Patient Complains | Multiline text | Yes | Patient's stated complaint(s) |
| Doctor Suggested | Multiline text | Yes | Doctor's assessment/recommendation |
| Consulting Doctor | User reference | Yes | Auto-populate from signed-in doctor; authorized override if needed |

### 5.2 Consultation rules

- A patient can have multiple consultations over time.
- A consultation may have zero, one, or multiple treatments.
- Consultation records must remain part of the patient's history.
- Clinical edits should be permission-controlled and audited.
- Consultation and treatment must be separate records so one consultation can be linked to multiple treatments.

---

## 6. Treatment Management

### 6.1 Treatment master

Maintain a reusable Treatment Master containing at least:

- Treatment name.
- Optional description/category.
- Active/inactive status.
- Organization/franchise/clinic availability scope.

The doctor selects a treatment from a searchable dropdown and may initiate an **Add New Treatment** action when permitted. New master entries should be subject to configured permissions and scope.

### 6.2 Add treatment form

| Field | Input | Required | Notes |
|---|---|---:|---|
| Patient | Linked patient | Yes | Auto-populated from workflow |
| Consultation | Linked consultation | Yes | Treatment may be associated with a consultation |
| Treatment | Treatment Master dropdown | Yes | Searchable; add-new action if authorized |
| Agreed Treatment Amount | Currency/number | Yes | Initial agreed amount |
| Started Today? | Yes/No | Yes |  |
| Today's Treatment Details | Multiline text | Conditional | Shown when treatment starts today |
| Treating Doctor | User reference | Yes |  |
| Branch | Branch reference | Yes | Based on current permitted context |

### 6.3 Treatment status

Proposed statuses:

- Planned
- Ongoing
- On Hold
- Completed
- Cancelled

Status transitions must be permission-controlled and audited. Completion does not require the treatment balance to be zero.

### 6.4 Multiple and ongoing treatments

- A patient may have multiple treatments ongoing at the same time.
- When a patient returns, show existing ongoing/on-hold treatments and allow the doctor to continue one or start a new treatment.
- The treatment selector should show the treatment name, start date, status, agreed amount, paid amount, and outstanding amount where the user has permission.
- Each treatment must have its own sessions, price history, payment allocation, follow-ups, and completion status.

### 6.5 Treatment session / progress form

| Field | Input | Required | Notes |
|---|---|---:|---|
| Treatment | Linked ongoing treatment | Yes | Selected from patient's treatments |
| Session Date | Date/time | Yes |  |
| Work Performed Today | Multiline text | Yes | Details of the session |
| Amount Received Today | Payment workflow | Optional | Prefer recording through the payment ledger, not an unlinked numeric field |
| Prescriptions | Linked prescription(s) | No | One or more as clinically required |
| Inventory usage | Linked consumption record(s) | No | Automatic or manual according to clinic configuration |

A treatment can have multiple sessions. A session must retain its own date, doctor, notes, and related records.

### 6.6 Treatment pricing history

- The agreed treatment price may change after treatment has started.
- Preserve the original amount and every subsequent price change.
- Record old amount, new amount, effective date, reason, user, and timestamp.
- Price changes must not rewrite prior payment records.
- Discounts/waivers should be separate financial adjustments, not hidden price edits.

### 6.7 Complete treatment form

When a treatment is completed, capture or confirm:

- Treatment and patient.
- Completion date.
- Original/agreed amount and current adjusted amount.
- Total payments allocated to the treatment.
- Discounts or waivers.
- Final amount due/settled.
- Completion notes.
- Remaining outstanding balance, if any.

A treatment may be marked completed with an outstanding receivable. The receivable remains visible until paid, adjusted, or formally written off by an authorized user.

---

## 7. Follow-up Management

### 7.1 Follow-up types

Support both:

1. **Treatment-level follow-up:** Linked to a specific treatment.
2. **Patient-level follow-up:** General follow-up not tied to one treatment.

### 7.2 Follow-up fields

| Field | Input | Notes |
|---|---|---|
| Patient | Patient reference | Required |
| Follow-up Type | Patient / Treatment | Required |
| Related Treatment | Treatment reference | Required only for treatment-level follow-up |
| Follow-up Interval | Positive integer | Number must be greater than zero |
| Interval Unit | Days / Months / Years | Required |
| Calculated Follow-up Date | System-calculated date | Based on configured date rules |
| Notes | Text | Optional |
| Status | Due / Completed / Rescheduled / Cancelled | Proposed operational status |

The receptionist should be able to view and manage follow-ups within their permissions. Doctors should be able to create and review clinical follow-ups.

### 7.3 Notifications

- Follow-up notification scheduling must be part of the MVP foundation.
- Actual email and WhatsApp delivery integrations may be implemented after the first wireframe/core workflows.
- Each clinic must be able to configure its sender email/number and preferred channel, subject to provider integration and verification.
- Proposed channels: email, WhatsApp, and normal text/SMS where the client confirms a provider and requirement.
- Maintain notification status/history and handle failed delivery/retry rules when integrations are added.

---

## 8. Prescription and Medicine Management

### 8.1 Medicine Master

Fields:

- Medicine name.
- Medicine type: Tablet, Tube, or Syrup.
- Active/inactive status.
- Optional default instructions or catalogue metadata.

Doctors should be able to search/select a predefined medicine and add a new medicine from the prescription workflow, subject to permission.

### 8.2 Prescription creation

Prescription is associated with a patient and normally a treatment session. It may contain multiple medicines.

| Field | Input | Notes |
|---|---|---|
| Medicine | Searchable Medicine Master | Required per prescription line |
| Medicine Type | Auto-populated | Tablet / Tube / Syrup |
| Morning | Checkbox |  |
| Afternoon | Checkbox |  |
| Night | Checkbox |  |
| Duration | Positive number of days | Used for tablet quantity calculation |
| Quantity / Size | Type-dependent | Tablet count calculated; tube/syrup size selected |
| Special Instructions | Text | Optional patient-facing instructions |

### 8.3 Quantity rules

- **Tablet:** Calculate total quantity from selected daily time slots multiplied by duration in days. Example: morning + night for 3 days = 6 tablets.
- **Syrup and Tube:** Select a predefined size such as Small, Medium, or Large. Do not require an exact quantity in the initial agreed workflow.
- The size catalogue/meaning should be configurable or clearly defined by the clinic where needed.

### 8.4 Prescription language and print

The doctor must be able to preview and print a patient-friendly prescription in:

- English
- Hindi
- Gujarati

The print layout should show clinic branding, patient details, medicine name, timing, duration, quantity/size, and special instructions. Medicine names may remain in their registered form; the patient-facing instructions should be translated and reviewed for accuracy. Translation should use approved text/templates rather than unreviewed automatic translation at print time.

---

## 9. Inventory Management

### 9.1 Product master / add inventory form

| Field | Input | Required | Notes |
|---|---|---:|---|
| Product Name | Text | Yes |  |
| Count | Positive number | Yes | Number of packs/containers purchased or stocked |
| Packing Type | Label/dropdown | No | Box / Packet; descriptive label initially |
| Quantity per Pack | Number | Yes | Example: 50 pieces per box |
| UOM | Dropdown/text | Yes | Example: Piece |
| Purchase Price | Currency | Yes | Record purchase price and currency |
| Expiry Date | Date | Conditional | Batch-wise expiry tracking; may be absent for non-expiring items |
| Notify When Count Equals | Positive number | Yes | Reorder threshold at which alert is generated |
| Branch | Branch reference | Yes | Stock is branch-scoped unless future transfer rules are defined |

Example: Syringe, 10 boxes, 50 pieces per box, UOM Piece, purchase price ₹5,000. The system should represent 10 containers and 500 pieces in total.

### 9.2 Purchase and reorder form

Users with permission can:

1. Purchase an existing product, with prior product details prefilled.
2. Add a new product and its initial stock.

Each purchase must create a distinct purchase batch with its own:

- Product.
- Supplier details, where captured.
- Purchase date.
- Quantity/count and pack size.
- Purchase price.
- Expiry date.
- Invoice/reference attachment, where available.
- Branch and creator.

Batch-level records are required so separate purchase lots and expiry dates are not collapsed into one product-level expiry date.

### 9.3 Container lifecycle

The user's required workflow is to track the container currently being used, not to treat a container as consumed at the moment it is opened.

Each container/pack should be identifiable within its purchase batch and have a lifecycle such as:

- Unopened
- In Use
- Finished

Workflow:

1. Staff selects **Start Using Next Container**.
2. The next available unopened container becomes **In Use**.
3. When the container is empty, staff selects **Mark Current Container as Finished**.
4. Staff can then start the next container.
5. The history records which user opened/finished the container and the relevant dates.

Opening a container must not automatically deduct the entire container's contents as consumed. The system must distinguish container status from the quantity actually consumed.

**Pending inventory detail:** Whether exact remaining units inside an opened container must be tracked, or whether the clinic only needs the opened/finished status. Also confirm whether multiple containers of the same product may be open at once. The initial default may be one active container, configurable per product/clinic.

### 9.4 Inventory consumption modes

Each clinic must be able to configure its inventory practice. Support:

- **Manual consumption:** Staff records use/consumption.
- **Automatic consumption:** Mapped inventory items are deducted when a configured treatment/session is recorded.
- **Hybrid consumption:** Some products are manual and others automatic.

Recommended configuration scope: clinic-wide defaults with product-level and treatment-to-product mapping overrides. The final configuration UX must make the effective rule clear to staff.

### 9.5 Inventory consumption form

Potential fields:

- Product.
- Purchase batch/container, where relevant.
- Quantity or container action.
- Related treatment/session, if applicable.
- Consumption date/time.
- Consumed by.
- Notes/reason.

The system must retain stock movement history and must not only overwrite an aggregate stock number.

### 9.6 Stock alerts and inventory reminders

- Notify when available count reaches the configured reorder threshold.
- The comparison rule should be clearly defined (for example, alert when available unopened count is less than or equal to the threshold).
- Clinic admin configures the daily reminder time for staff to update inventory consumption.
- Support expiry alerts based on a configurable warning period.
- Low-stock, expiry, and daily update reminders should be visible in the application; external delivery channels can be configured when integrations are available.

### 9.7 Inventory valuation

Show both:

1. **Purchase expenditure:** Amount spent on purchases during the selected reporting period.
2. **Current stock value:** Value of remaining available inventory at the selected valuation basis.

**Valuation method remains to be confirmed:** FIFO, weighted average, or another method. The selected method must be used consistently in reports.

### 9.8 Inventory history and controls

- Record purchases, openings, finished containers, manual consumption, automatic consumption, corrections, write-offs, and expiry adjustments.
- Maintain an inventory movement ledger with user and timestamp.
- Expired stock should be blocked from normal consumption by default; any authorized override should be audited.
- Consider supplier management and invoice attachments as part of the expanded inventory scope.

---

## 10. Financial Management

### 10.1 Payment methods

Support:

- Cash
- UPI
- Debit/credit card
- Bank transfer

Store a transaction/reference number where applicable. Payment collection must support partial and multiple payments against a treatment.

### 10.2 Payment record

A payment record should include:

- Patient.
- Clinic/branch.
- Payment date/time.
- Amount.
- Payment method.
- Transaction/reference details where applicable.
- Recorded by.
- Receipt number and receipt status.
- Notes.

Payments should be represented in a dedicated payment ledger and linked to one or more treatment allocations where applicable.

### 10.3 Refunds

- Support full and partial refunds.
- A refund must be a separate transaction linked to the original payment.
- Never delete or overwrite the original payment to represent a refund.
- Capture refund amount, date, reason, method, reference, and user.
- Refund permissions and approval requirements must be configurable.

### 10.4 Discounts, waivers, and price changes

- Maintain treatment price history separately from payments.
- Record discounts/waivers as explicit financial adjustments.
- Capture amount, reason, date, user, and approval where required.
- Keep outstanding balances even after a treatment is marked completed.
- Provide a controlled write-off process if the clinic chooses to write off an outstanding balance.

### 10.5 Financial definitions

Reports must distinguish:

- **Treatment value/agreed value:** Current agreed value of treatments after recorded price adjustments, before separately presented discounts/waivers as defined by the report.
- **Net collections:** Payments received less refunds for the reporting period.
- **Outstanding receivable:** Amount still due from patients after allocations and approved adjustments.
- **Discounts/waivers:** Explicit amounts reduced or waived.

Financial reports must use precise labels and document whether figures are based on treatment date, payment date, or adjustment date.

### 10.6 Treatment-wise financial reporting

The client specifically requires:

- Treatment-wise revenue.
- Treatment-wise outstanding income/balance.

The report should show, per treatment type:

- Number of treatments.
- Treatment/agreed value.
- Discounts/waivers.
- Net amount due.
- Amount collected (net of refunds, with date basis clearly shown).
- Outstanding amount.

Also provide filters by date range, branch, doctor, treatment, and status, subject to permissions.

### 10.7 Other financial reports

- Patient-wise outstanding balances.
- Payment collection by date and payment method.
- Refund report.
- Discount/waiver report.
- Doctor-wise treatment and collection report.
- Monthly financial summary.
- Export to CSV/Excel.

**Payment allocation decision pending:** Whether one payment may be split across multiple treatments for the same patient in a single transaction. Recommended: support this through explicit payment allocations.

---

## 11. Dashboards and Reports

All dashboards should default to the current month and support date filtering, including a custom range. Branch and organization filters should appear where the user has access.

### 11.1 Doctor dashboard

- Ongoing treatments.
- Completed treatments.
- Treatment-wise revenue/value.
- Treatment-wise outstanding balances.
- Collections, where permitted.
- Upcoming and overdue follow-ups.
- Patient activity and recent consultations.
- Doctor-wise clinical/financial performance where relevant.
- Low-stock and expiry alerts where permitted.

### 11.2 Receptionist dashboard

- Today's patient visits.
- New patient registrations.
- Follow-ups due today and upcoming.
- Patients with pending payments, subject to configured visibility.
- Payments collected today.
- Low-stock products.
- Inventory update reminder.
- Quick actions: register patient, search patient, record payment, view follow-ups, record inventory use, add purchase.

### 11.3 Clinic admin dashboard

- Total patients and new registrations.
- Active doctors/staff.
- Ongoing and completed treatments.
- Treatment value, net collections, outstanding receivables.
- Discounts and refunds.
- Treatment-wise revenue and outstanding.
- Inventory purchase expenditure.
- Current inventory value.
- Low-stock and expiring products.
- User activity/audit overview.

### 11.4 Franchise/organization dashboard

Subject to explicit permissions:

- Consolidated KPIs across permitted franchisees and branches.
- Branch-wise comparisons.
- Treatment-wise value, collection, and outstanding.
- Inventory expenditure and stock value by branch.
- Patient and treatment volume trends.
- Drill-down to branch-level data only where authorized.

### 11.5 Dashboard presentation

Use readable KPI cards, trends, and simple charts. Avoid crowding the dashboard. Every metric must have a clear definition and a date basis.

---

## 12. Notifications and Clinic Configuration

### 12.1 Clinic configuration

- Clinic/branch profile and contact details.
- Logo and branding for prescriptions and receipts.
- Sender email and/or WhatsApp number configuration.
- Preferred notification channels.
- Follow-up reminder configuration.
- Daily inventory reminder time.
- Low-stock threshold defaults.
- Expiry warning period.
- Inventory consumption mode and mappings.
- User roles and permissions.

### 12.2 Notification types

- Patient follow-up reminders.
- Low-stock/reorder alerts.
- Expiry warnings.
- Daily inventory update reminders.
- Other operational notifications as introduced.

The application should retain a notification history, delivery status, and relevant recipient/channel information when integrations are implemented.

---

## 13. Audit, Security, Privacy, and Data Management

### 13.1 Audit logs

Record at minimum:

- User login/security-relevant events, where supported.
- Patient record creation and material edits.
- Consultation/treatment creation and edits.
- Treatment status changes.
- Treatment price changes.
- Payments, refunds, discounts, waivers, and write-offs.
- Inventory purchases, container state changes, consumption, and adjustments.
- Role/permission changes.
- Clinic/franchise configuration changes.
- Exports and sensitive record access where appropriate.

Each audit record should capture actor, timestamp, action, entity, entity ID, and relevant before/after values where appropriate.

### 13.2 Security requirements

- Enforce tenant and branch scoping on all data access.
- Enforce RBAC server-side.
- Securely store patient photographs and attachments; do not expose public permanent file URLs for sensitive documents.
- Validate uploads on the server.
- Protect sensitive data in transit and at rest using appropriate platform controls.
- Keep secrets and integration credentials out of source code and client-side bundles.
- Provide secure export and backup/restore processes.

### 13.3 Data export and backup

- Authorized users should be able to export relevant patient, financial, and inventory data.
- Exports must respect tenant, branch, and role permissions.
- Include backup and recovery planning.
- Provide a data export process for organizations ending their subscription, subject to the agreed retention and legal policy.

### 13.4 Privacy and retention policy

Patient records contain sensitive personal and clinical information. Before production launch, the business must define consent, privacy notice, retention, deletion/de-identification, and data access policies appropriate to its operating jurisdictions. Deletion must not break audit or financial obligations; retention and correction workflows should be designed deliberately.

---

## 14. Proposed Application Navigation

### 14.1 Shared navigation

- Dashboard
- Patients
- Consultations
- Treatments
- Prescriptions
- Follow-ups
- Payments / Financials
- Inventory
  - Products
  - Purchases
  - Stock Usage / Containers
  - Stock Movement History
  - Suppliers (expanded scope)
- Reports
- Masters
  - Treatment Master
  - Medicine Master
- Administration
  - Users & Roles
  - Clinic / Branch Settings
  - Franchise / Organization Settings (where applicable)
  - Notifications
  - Audit Logs

The visible navigation and available actions must change according to the signed-in user's permissions and organization context.

---

## 15. Form and Screen Inventory

| # | Screen / Form | Primary user | Notes |
|---:|---|---|---|
| 1 | Login / organization selection | All users | Organization/branch context where user has multiple assignments |
| 2 | Doctor dashboard | Doctor | Clinical and permitted financial overview |
| 3 | Receptionist dashboard | Receptionist | Daily operational overview |
| 4 | Admin dashboard | Clinic Admin | Clinic-wide oversight |
| 5 | Franchise dashboard | Franchise Admin | Consolidated/branch reporting with permissions |
| 6 | Patient listing/search | Receptionist, Doctor, Admin | Search and filters |
| 7 | Patient registration | Receptionist, Admin | Includes 5 MB photograph upload/capture |
| 8 | Patient profile | Receptionist, Doctor, Admin | Timeline and linked records |
| 9 | Consultation entry | Doctor | Patient complaints and doctor suggestions |
| 10 | Treatment selection/add | Doctor | Treatment Master and add-new flow |
| 11 | Treatment session/progress | Doctor | Work performed and related prescription/consumption |
| 12 | Treatment completion | Doctor, authorized Admin | Completion with possible outstanding balance |
| 13 | Follow-up creation/manage | Doctor, Receptionist | Patient- or treatment-level |
| 14 | Medicine Master | Doctor, Admin | Add/search medicines |
| 15 | Prescription creation | Doctor | Multiple medicine lines and schedule |
| 16 | Prescription preview/print | Doctor, permitted staff | English, Hindi, Gujarati |
| 17 | Payment collection | Receptionist, Doctor, Admin | Multiple methods and partial payments |
| 18 | Payment/refund history | Receptionist, Doctor, Admin | Permission-dependent |
| 19 | Inventory product listing | Receptionist, Admin | Stock and reorder status |
| 20 | Add/edit inventory product | Receptionist, Admin | Product details and threshold |
| 21 | Inventory purchase/reorder | Receptionist, Admin | Existing product prefill or new product |
| 22 | Batch details | Receptionist, Admin | Batch-level expiry and purchase information |
| 23 | Container management | Receptionist, Admin | Start next container / mark finished |
| 24 | Inventory consumption | Receptionist, authorized users | Manual or automatic/hybrid rules |
| 25 | Inventory movement history | Receptionist, Admin | Traceability |
| 26 | Treatment and medicine masters | Admin; doctor where permitted | Shared or local scope to be configured |
| 27 | User and role management | Clinic Admin, Franchise Admin | Scope-aware RBAC |
| 28 | Clinic/branch configuration | Clinic Admin | Notifications, stock rules, branding |
| 29 | Franchise/organization management | Franchise Admin | Franchisees, branches, templates |
| 30 | Financial reports | Doctor/Admin; franchise role as permitted | Treatment-wise revenue and outstanding |
| 31 | Inventory reports | Receptionist/Admin; franchise role as permitted | Expenditure, stock value, alerts |
| 32 | Audit logs | Authorized Admin | Search/filter/export as permitted |

---

## 16. End-to-End MVP User Journeys

### Journey A — New patient to first treatment

1. Receptionist opens Patient Registration.
2. Enters required details and optionally captures/uploads the patient photograph.
3. System checks for possible duplicate patient records without blocking duplicate phone numbers.
4. Patient is saved and the Patient Profile opens.
5. Doctor opens the patient and creates a consultation.
6. Doctor records patient complaints and recommendations.
7. Doctor adds one or more treatments from the Treatment Master.
8. Doctor records whether treatment starts today and documents the work performed.
9. Doctor creates a prescription and previews it in the selected language.
10. Payment is recorded through the payment ledger, if received.
11. Doctor creates patient-level and/or treatment-level follow-up if required.

### Journey B — Returning patient and ongoing treatment

1. Receptionist searches for the patient.
2. Patient Profile displays clinical history, ongoing treatments, and balances permitted for the receptionist.
3. Doctor selects an existing ongoing treatment or starts a new treatment.
4. Doctor records a new treatment session and work performed.
5. Payment is recorded and allocated to the relevant treatment(s).
6. Doctor updates follow-up and prescription as required.
7. Doctor may complete the treatment even if an outstanding balance remains.
8. Outstanding receivable remains visible until settled or formally written off.

### Journey C — Inventory purchase and container lifecycle

1. Receptionist selects an existing product or creates a new product.
2. Records purchase quantity, pack size, UOM, price, and expiry.
3. System creates a distinct purchase batch.
4. Staff starts using the next unopened container.
5. Container changes to In Use; it is not treated as fully consumed merely because it was opened.
6. When empty, staff marks the current container Finished.
7. Staff starts the next container.
8. Consumption follows the clinic's configured manual, automatic, or hybrid rule.
9. Stock threshold and expiry checks generate alerts as configured.

### Journey D — Financial reporting

1. Authorized user opens Financial Reports.
2. Selects reporting period, branch, doctor, and/or treatment filters.
3. Reviews treatment-wise value, discounts, net collections, refunds, and outstanding receivables.
4. Exports report if permitted.
5. Franchise-level users see consolidated or branch-level data only within their granted scope.

---

## 17. MVP Scope and Later Releases

### 17.1 Client demonstration / wireframe scope

The wireframe should demonstrate the main workflows using realistic dummy data and simulated interactions. No production database or notification integration is required for the clickable wireframe.

Include:

- Role-based navigation previews for doctor, receptionist, clinic admin, and franchise admin.
- Patient listing, registration, photograph upload UI, and patient profile.
- Consultation creation.
- Multiple treatments per consultation.
- Treatment session and completion flows.
- Treatment pricing history representation.
- Prescription creation and English/Hindi/Gujarati preview states.
- Payment collection, outstanding balance, discounts, and refund screens.
- Inventory purchase, batch listing, container lifecycle, and consumption configuration.
- Doctor, receptionist, clinic admin, and franchise dashboards.
- Treatment-wise revenue and outstanding reports.
- Clinic/branch/franchise context and sample consolidated reporting.

### 17.2 MVP implementation priorities

**Core:** Patient management, consultation, treatment/session management, prescription, financial ledger, inventory/batches/containers, RBAC, tenant and branch isolation, dashboards, audit history, and configuration.

**Notification foundation:** Follow-up and stock reminder scheduling/configuration in the MVP; actual email/WhatsApp integrations can follow as provider credentials and templates are finalized.

### 17.3 Later/expanded scope

- Appointment calendar and scheduling.
- Advanced clinical templates.
- Advanced patient document and imaging management.
- Patient consent workflow.
- Supplier management and purchase invoice integrations.
- Advanced financial reconciliation.
- Subscription plans and SaaS billing.
- Automated WhatsApp/email/SMS integrations and communication history.
- Advanced franchise analytics and centrally governed catalogue management.

Priorities can be adjusted after client review of the wireframe.

---

## 18. Database and Technical Constraints

### 18.1 Confirmed database requirement

**MySQL is the required database for this product.** PostgreSQL must not be used for the product's database implementation.

### 18.2 Data modelling domains

The MySQL schema should be designed around the following domains/entities. Exact table names and normalization are implementation decisions:

**Organization and access**
- organizations / franchise brands
- franchisees (where modeled separately)
- clinics
- branches
- users
- roles
- permissions
- role_permissions
- user_role_assignments
- user_branch_assignments

**Patient and clinical**
- patients
- patient_photos / file references
- consultations
- treatments
- treatment_sessions
- treatment_price_history
- follow_ups
- medicine_master
- prescriptions
- prescription_items
- patient_attachments

**Financial**
- payments
- payment_allocations
- refunds
- discounts_or_waivers
- write_offs
- receipts

**Inventory**
- inventory_products
- suppliers
- purchase_orders / purchases
- purchase_batches
- containers
- stock_movements
- consumption_rules
- treatment_inventory_mappings
- inventory_adjustments

**Platform services**
- clinic_settings
- notification_settings
- notification_jobs / notification_history
- audit_logs
- export_jobs, if asynchronous exports are introduced

### 18.3 Data integrity requirements

- Use stable primary keys and explicit foreign keys where appropriate.
- Apply organization/tenant and branch scoping consistently.
- Use database transactions for payment allocation, refund processing, and stock movements.
- Preserve financial and inventory history with append-only transaction records or controlled reversal/adjustment records.
- Store currency consistently and define the currency per organization/clinic; INR is expected for the initial client context but should not be hardcoded if SaaS expansion is intended.
- Store timestamps consistently and display them in the clinic's configured timezone.
- Do not store patient image binary data directly in relational patient rows; store secure file references and metadata.
- Index common search and reporting fields while ensuring indexes do not compromise tenant isolation.

### 18.4 Architecture considerations

- Tenant and branch scope must be enforced in every API/service operation.
- Franchise reporting must aggregate only records the requesting user is authorized to see.
- Financial and inventory updates should be atomic and concurrency-safe.
- Notifications should be queued/retryable when external delivery is added.
- Audit records should be protected from ordinary editing/deletion.
- The wireframe may use mock/local data, but should reflect the intended API and data relationships closely enough to avoid misleading workflows.

---

## 19. Open Decisions and Risks

These items were not fully resolved in the requirements discussion. They should be tracked rather than silently assumed.

| ID | Area | Open decision | Suggested default / note |
|---|---|---|---|
| O-01 | Franchise privacy | Can patients be searched across branches or franchisees? | Keep patient records isolated by clinic/franchisee by default; allow explicit shared access if approved |
| O-02 | Franchise masters | Are treatment and medicine masters centrally controlled, locally editable, or centrally templated with local overrides? | Central templates with controlled local overrides |
| O-03 | Franchise reporting | What patient-level and financial details may a franchisor see? | Aggregated reporting by default; detailed access explicitly granted |
| O-04 | Branch inventory | Can stock be transferred between branches? | Support a transfer workflow in a later phase; do not assume stock is shared |
| O-05 | Container tracking | Is opened-container remaining quantity tracked, or only In Use/Finished state? | Confirm with clinic; container state is required either way |
| O-06 | Multiple open containers | Can multiple containers of one product be In Use simultaneously? | One active container by default, configurable |
| O-07 | Payment allocation | Can one payment be split across several treatments for one patient? | Recommended: yes, with explicit allocation records |
| O-08 | Inventory valuation | Which cost valuation method should current stock value use? | Choose FIFO or weighted average before financial inventory reports are finalized |
| O-09 | Follow-up channels | Which exact providers/channels are required for normal message, WhatsApp, and email? | Keep channel/provider configuration extensible; confirm providers and templates |
| O-10 | Medicine sizes | What exactly constitutes Small/Medium/Large for tube and syrup products? | Define clinic/medicine-specific size labels |
| O-11 | Patient identity | Is the patient ID unique per clinic, franchisee, or entire franchise organization? | Unique within clinic/tenant scope; confirm cross-branch patient identity policy |
| O-12 | Tax and invoicing | Are GST, tax invoices, invoice numbering, and tax configuration required? | Confirm with client before production financial implementation |
| O-13 | Appointment scheduling | Is appointment booking/calendar part of the first MVP? | Treat as later scope unless client requests it now |
| O-14 | Currency and timezone | Can a franchise operate across currencies/timezones? | Start with clinic-configured currency/timezone; avoid hardcoded assumptions |
| O-15 | Retention and consent | What privacy notice, patient consent, retention, and deletion rules apply? | Define before production launch |
| O-16 | Payment approvals | What roles/limits apply to refunds, discounts, write-offs, and price changes? | Configurable approval matrix |
| O-17 | Inventory automation | Which treatments map to which inventory products and how much is deducted? | Configurable treatment-to-product mapping with clinic-specific quantities |

### 19.1 Key risks to address in design

- Incorrect tenant scoping could expose one clinic's patient or financial data to another.
- Incorrect payment allocation or refund logic could produce unreliable outstanding balances.
- Treating an opened container as fully consumed would misstate inventory; container status and actual consumption must remain distinct.
- Combining treatment price changes and discounts would make financial reporting difficult to reconcile.
- Franchise-level visibility must be carefully permissioned to protect clinical and personal information.
- The system must avoid double deductions when automatic and manual inventory consumption are both configured.

---

## 20. Wireframe and Client Demonstration Plan

### 20.1 Prototype objectives

The clickable prototype is intended to validate the workflow and screen layout with the client before backend implementation. It should not be represented as a production-ready system.

### 20.2 Prototype roles and sample data

Use sample logins or a role switcher to preview:

- Receptionist
- Doctor
- Clinic Admin
- Franchise Admin

Use fictional patient, treatment, payment, medicine, and inventory data. Do not use real patient information in the demonstration.

### 20.3 Recommended prototype build order

1. Application shell, navigation, organization/branch selector, and role preview.
2. Receptionist dashboard and patient registration/list/profile.
3. Doctor dashboard, consultation, treatment, and session flows.
4. Prescription creation and language preview.
5. Payment ledger, partial payment, refund, and treatment-wise financial report.
6. Inventory products, purchases, batches, and container lifecycle.
7. Clinic configuration, RBAC preview, and franchise dashboard.
8. Responsive review, validation states, and client-demo polish.

### 20.4 Hosting

The agreed plan is to build the wireframe and host the prototype on Vercel for client review. The prototype may use mock data/local browser storage. Production persistence and integrations are separate implementation phases.

---

## 21. Acceptance Criteria for the Wireframe

The wireframe is ready for client demonstration when:

- A user can switch between the proposed roles and see role-appropriate navigation.
- The prototype demonstrates standalone clinic, branch, and franchise contexts.
- A receptionist can complete a simulated patient registration, including photo upload UI and duplicate-phone warning.
- A doctor can record a consultation and add multiple treatments.
- An ongoing treatment can be selected for a later session, and a separate new treatment can be created.
- Treatment price changes are visibly represented as history.
- A treatment can be completed while retaining an outstanding balance.
- A prescription can be created and previewed in English, Hindi, and Gujarati.
- A payment, partial payment, refund, and discount/waiver can be demonstrated without erasing transaction history.
- Treatment-wise revenue and outstanding reports are available in the prototype.
- Inventory purchase creates a batch and shows batch-specific expiry.
- Staff can start using the next container and mark the current container finished.
- Manual, automatic, and hybrid consumption settings are represented.
- Dashboards support current-month and date-range filters.
- The client can navigate the main workflows without dead-end buttons or misleading controls.

---

## 22. Confirmed Decisions Summary

The following are explicitly confirmed by the product owner/client discussion:

1. The product is a SaaS for multiple independent clinics and must support a franchise model.
2. Clinic/tenant data must be isolated.
3. **The database must be MySQL.**
4. RBAC is required, with receptionist permissions configurable by the clinic admin.
5. Duplicate patient phone numbers are allowed.
6. Patient registration includes name, phone, optional WhatsApp number with same-as-phone checkbox, email, address, city, and optional photograph (camera/upload, maximum 5 MB).
7. A consultation contains patient complaints and doctor suggestions.
8. One consultation may have multiple treatments.
9. Treatments are selected from a Treatment Master, with an add-new option for authorized users.
10. Treatments support multiple sessions and multiple simultaneous ongoing treatments for the same patient.
11. Treatment pricing may change, but history must be preserved.
12. A treatment may be completed with an outstanding balance.
13. Payment methods include cash, UPI, card, and bank transfer; refunds are required.
14. Follow-ups can be attached to a treatment or to the patient generally.
15. Prescriptions support English, Hindi, and Gujarati printing.
16. Tablet quantity is calculated from selected times of day and duration; tube/syrup uses size selection (Small/Medium/Large).
17. Inventory records include product, count, packing label, quantity per pack, UOM, purchase price, expiry, and reorder threshold.
18. Inventory expiry is batch-wise.
19. Container tracking must distinguish an open/in-use container from a finished container; opening one does not mean it is already consumed.
20. Inventory consumption supports manual, automatic, and hybrid/configurable operation because clinics may work differently.
21. Inventory valuation must show both purchase expenditure and current stock value.
22. The client requires treatment-wise revenue and outstanding income reporting.
23. The dashboard defaults to the current month and allows date filtering.
24. Additional capabilities such as patient timeline, search, payment ledger, inventory movement history, audit logs, exports, backups, and alerts are approved for consideration in the product scope.
25. The wireframe will be built first and hosted on Vercel for client demonstration before production implementation.

---

**End of document**
