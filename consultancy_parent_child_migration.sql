-- DentalDesk Pro -- Parent-Child Consultancy migration (MySQL)
-- Status: NOT APPLIED by the prototype. Review, adapt table/column names to your
-- live schema, back up, test on staging, then run. The browser prototype in
-- index.html stores the same fields in localStorage; it does not run this SQL.
--
-- Field mapping (prototype -> suggested production columns):
--   consultations.id        -> ConsultancyID
--   consultations.pid       -> PatientID
--   consultations.branch    -> ClinicID (use your branch/clinic column if named so)
--   consultations.parentId  -> ParentConsultancyID (NULL for Initial)
--   consultations.type      -> ConsultancyType ('Initial' / 'Follow-up')
--   consultations.d         -> VisitDate
--   consultations.complaint -> PatientComplaints
--   consultations.suggestion-> DoctorSuggestions
--   consultations.relTid    -> RelatedTreatmentID (NULL when none)
--   consultations.createdBy -> CreatedBy
--   consultations.createdAt -> CreatedAt
--
-- Suggested API changes for production (not implemented in the prototype):
--   POST /api/consultations                              Create an Initial consultancy (ParentConsultancyID = NULL).
--   POST /api/consultations/{parentId}/follow-ups        Create a Follow-up consultancy under an Initial parent.
--   GET  /api/patients/{patientId}/consultation-history  Parent consultancies, each with its follow-up children.
--   Server must repeat the app checks: same patient, same clinic, parent is Initial,
--   related treatment (if any) belongs to the patient. Queue linkage is held for a later phase.

-- 1) Inspect first. Do not skip this.
-- DESCRIBE consultations;
-- DESCRIBE patients;
-- SHOW CREATE TABLE consultations;

-- 2) Extend the EXISTING consultancy table. Do not create a duplicate table.
--    Remove any line whose column already exists in your schema.
ALTER TABLE consultations
  ADD COLUMN ParentConsultancyID VARCHAR(32) NULL,
  ADD COLUMN ConsultancyType ENUM('Initial','Follow-up') NOT NULL DEFAULT 'Initial',
  ADD COLUMN VisitDate DATE NULL,
  ADD COLUMN RelatedTreatmentID VARCHAR(32) NULL,
  ADD COLUMN ClinicID VARCHAR(32) NULL,
  ADD COLUMN CreatedBy VARCHAR(128) NULL,
  ADD COLUMN CreatedAt DATETIME NULL,
  ADD COLUMN UpdatedAt DATETIME NULL;

-- 3) Backfill existing rows as Initial consultancies. Old rows stay readable and unchanged in content.
UPDATE consultations
SET ConsultancyType = 'Initial',
    ParentConsultancyID = NULL
WHERE ParentConsultancyID IS NULL
  AND (ConsultancyType IS NULL OR ConsultancyType = '');

-- If your table already stores the visit/consultation date in another column, copy it once, for example:
-- UPDATE consultations SET VisitDate = ConsultationDate WHERE VisitDate IS NULL;

-- 4) Integrity: a follow-up must point at a real consultancy, and cycles must be impossible.
--    The self foreign key stops dangling parents. Same-patient / same-clinic and
--    "parent must be Initial" cannot be expressed by this key alone, so the API
--    must validate them in the same transaction (the prototype validates them in the form save).
ALTER TABLE consultations
  ADD INDEX idx_consult_parent (ParentConsultancyID),
  ADD INDEX idx_consult_patient_visit (PatientID, VisitDate),
  ADD CONSTRAINT fk_consult_parent
    FOREIGN KEY (ParentConsultancyID) REFERENCES consultations (ConsultancyID)
    ON DELETE RESTRICT ON UPDATE CASCADE;

-- Optional, if RelatedTreatmentID should be a real foreign key in your schema:
-- ALTER TABLE consultations
--   ADD CONSTRAINT fk_consult_related_treatment
--     FOREIGN KEY (RelatedTreatmentID) REFERENCES treatments (TreatmentID)
--     ON DELETE SET NULL ON UPDATE CASCADE;

-- 5) Patient email stays OPTIONAL (Section 11 of the feature request).
--    Run only if your patients table currently makes email NOT NULL.
-- ALTER TABLE patients MODIFY COLUMN Email VARCHAR(255) NULL;
-- App/API rule: reject an email only when a non-empty value fails format checks.
-- Never reject a patient only because email is empty or NULL.

-- 6) Checks after running (on staging first):
-- SELECT ConsultancyType, COUNT(*) FROM consultations GROUP BY ConsultancyType;
-- SELECT * FROM consultations WHERE ConsultancyType = 'Follow-up' AND ParentConsultancyID IS NULL;
-- The second query must return no rows.
