-- =============================================================================
--  INTRAVERSE — Flyway migration V1.0
--  Level 1 "Curriculum": tables and declarative constraints
-- -----------------------------------------------------------------------------
--  Source       : LDM v0.5.2 (level 1), PDM level 1 v0.1
--  DBMS         : PostgreSQL 18 (compatible 16+)
--  Content      : 12 tables, keys, CHECKs, partial unique indexes, exclusion.
--  Out of scope : triggers (CL-01, 06, 07, 08, 11) are in V1.1.
--
--  Code legend
--    RM-xx  business rule (Domain v0.2)
--    CL-xx  logical constraint (LDM v0.5.2)
--
--  Constraint naming convention (helps reading error messages):
--    pk_<table>              primary key
--    fk_<table>_<target>     foreign key
--    uk_<table>_<column>     unique
--    ck_<table>_<rule>       domain constraint (CHECK)
--    ex_<table>_<rule>       exclusion constraint
--    ux_<table>_<rule>       partial unique index
--
--  Flyway rule: once applied, this file must never be modified.
--  Any change goes into a new migration (V1.2, V2.0...).
-- =============================================================================

-- Why GiST:
-- ---------
--    GiST stands for Generalized Search Tree. It is a very powerful index type.
--    The btree_gist extension is required by the CL-10 exclusion constraint
--    ("Only one active enrollment; no overlapping periods") on table enrollment:
--    it allows combining '=' on an integer and '&&' on a period in one GiST index.
CREATE EXTENSION IF NOT EXISTS btree_gist;


-- =============================================================================
--  1. USERS AND ROLES
-- =============================================================================

CREATE TABLE appuser (
    appuser_id     INTEGER       GENERATED ALWAYS AS IDENTITY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    email          VARCHAR(254)  NOT NULL,
    password_hash  VARCHAR(255)  NOT NULL,
    campus         VARCHAR(50)   NOT NULL DEFAULT 'Marseille',
    created_at     TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT pk_appuser        PRIMARY KEY (appuser_id),
    CONSTRAINT uk_appuser_email  UNIQUE (email),
    -- Emails are stored in lowercase: "Camille@x.fr" and "camille@x.fr"
    -- cannot coexist. The format check is deliberately simple (x@y.z).
    CONSTRAINT ck_appuser_email_lower   CHECK (email = lower(email)),
    CONSTRAINT ck_appuser_email_format  CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

COMMENT ON TABLE  appuser               IS 'Person who logs into the intranet. Their roles are stored in student, teacher, staff.';
COMMENT ON COLUMN appuser.password_hash IS 'Password hash (bcrypt), never the plain-text password.';
COMMENT ON COLUMN appuser.created_at    IS 'Account creation date and time, set by the database.';


-- Specialization: each role's primary key is ALSO a foreign key
-- to appuser. A role cannot exist without its user.

CREATE TABLE student (
    student_id    INTEGER      NOT NULL,
    student_code  VARCHAR(20)  NOT NULL,

    CONSTRAINT pk_student          PRIMARY KEY (student_id),
    CONSTRAINT fk_student_appuser  FOREIGN KEY (student_id)
        REFERENCES appuser (appuser_id) ON DELETE RESTRICT,
    CONSTRAINT uk_student_code     UNIQUE (student_code)            -- CL-03
);

COMMENT ON TABLE student IS 'Student role of a user (RM-02).';


CREATE TABLE teacher (
    teacher_id    INTEGER      NOT NULL,
    teacher_code  VARCHAR(20),

    CONSTRAINT pk_teacher         	PRIMARY KEY (teacher_id),
    CONSTRAINT fk_teacher_appuser 	FOREIGN KEY (teacher_id)
									REFERENCES appuser (appuser_id) ON DELETE RESTRICT,
    -- UNIQUE accepts several NULLs: only filled-in codes must be unique.
    CONSTRAINT uk_teacher_code     UNIQUE (teacher_code)            -- CL-03
);

COMMENT ON TABLE teacher IS 'Teacher role of a user (RM-02).';


CREATE TABLE staff (
    staff_id    INTEGER      NOT NULL,
    staff_code  VARCHAR(20),
    admin       VARCHAR(10)  NOT NULL DEFAULT 'STD',

    CONSTRAINT pk_staff          PRIMARY KEY (staff_id),
    CONSTRAINT fk_staff_appuser  FOREIGN KEY (staff_id)
								REFERENCES appuser (appuser_id) ON DELETE RESTRICT,
    CONSTRAINT uk_staff_code     UNIQUE (staff_code),               -- CL-03
    CONSTRAINT ck_staff_admin    CHECK (admin IN ('STD', 'PEDAGO', 'MANAGE', 'SUPADMIN'))
);

COMMENT ON TABLE  staff       IS 'Staff role of a user (RM-02).';
COMMENT ON COLUMN staff.admin IS 'Administration permission level, one per employee (RM-03, CL-02). STD = no administration rights.';


-- =============================================================================
--  2. WORK-STUDY (APPRENTICESHIP)
-- =============================================================================

CREATE TABLE apprentice_contract (
    contract_id     INTEGER      GENERATED ALWAYS AS IDENTITY,
    student_id      INTEGER      NOT NULL,
    contract_immat  VARCHAR(50)  NOT NULL,
    start_at        DATE         NOT NULL,
    finish_at       DATE         NOT NULL,
    terminated_at   DATE,

    CONSTRAINT pk_apprentice_contract          PRIMARY KEY (contract_id),
    CONSTRAINT fk_apprentice_contract_student  FOREIGN KEY (student_id)
				REFERENCES student (student_id) ON DELETE RESTRICT,
    CONSTRAINT ck_apprentice_contract_finish      CHECK (finish_at > start_at),
    CONSTRAINT ck_apprentice_contract_terminated  CHECK (terminated_at >= start_at)
);

-- CL-04: at most one active contract per student.
-- PARTIAL unique index: it only covers rows where terminated_at is empty.
CREATE UNIQUE INDEX ux_apprentice_contract_active
    ON apprentice_contract (student_id)
    WHERE terminated_at IS NULL;

COMMENT ON TABLE  apprentice_contract               IS 'Work-study contract of a student. Active as long as terminated_at is empty.';
COMMENT ON COLUMN apprentice_contract.terminated_at IS 'Actual end or early termination, entered by staff (RM-06).';


-- =============================================================================
--  3. GRADUATIONS AND SKILLS
-- =============================================================================

CREATE TABLE graduation (
    graduation_id  INTEGER       GENERATED ALWAYS AS IDENTITY,
    rncp_code      VARCHAR(20),
    custom_code    VARCHAR(20),
    label          VARCHAR(150)  NOT NULL,
    description    TEXT,
    avail_since    DATE,
    avail_until    DATE,
    integrated_at  DATE,
    level          SMALLINT,

    CONSTRAINT pk_graduation              PRIMARY KEY (graduation_id),
    CONSTRAINT uk_graduation_rncp_code    UNIQUE (rncp_code),
    CONSTRAINT uk_graduation_custom_code  UNIQUE (custom_code),
    CONSTRAINT ck_graduation_avail        CHECK (avail_until >= avail_since),
    -- CL-05: exactly one of the two codes is filled in.
    -- num_nonnulls() counts the non-null arguments.
    CONSTRAINT ck_graduation_one_code     CHECK (num_nonnulls(rncp_code, custom_code) = 1)
);

COMMENT ON TABLE  graduation       IS 'Degree or certification, identified by an RNCP code or a school code.';
COMMENT ON COLUMN graduation.level IS 'Degree level (e.g. 6 for a 3-year bachelor).';


CREATE TABLE skill (
    skill_id     INTEGER       GENERATED ALWAYS AS IDENTITY,
    code         VARCHAR(20)   NOT NULL,
    label        VARCHAR(150)  NOT NULL,
    description  TEXT,

    CONSTRAINT pk_skill       PRIMARY KEY (skill_id),
    CONSTRAINT uk_skill_code  UNIQUE (code)                         -- CL-06
);

COMMENT ON TABLE skill IS 'Assessable skill, linked to one or more graduations.';


CREATE TABLE graduation_skill (
    graduation_id  INTEGER  NOT NULL,
    skill_id       INTEGER  NOT NULL,

    CONSTRAINT pk_graduation_skill             PRIMARY KEY (graduation_id, skill_id),
    CONSTRAINT fk_graduation_skill_graduation  FOREIGN KEY (graduation_id)
        REFERENCES graduation (graduation_id) ON DELETE RESTRICT,
    CONSTRAINT fk_graduation_skill_skill       FOREIGN KEY (skill_id)
        REFERENCES skill (skill_id) ON DELETE RESTRICT
);

COMMENT ON TABLE graduation_skill IS 'Contains association: skills of a graduation.';


-- =============================================================================
--  4. PROGRAMS AND COHORTS
-- =============================================================================

CREATE TABLE school_program (
    program_id      INTEGER       GENERATED ALWAYS AS IDENTITY,
    graduation_id   INTEGER       NOT NULL,
    label           VARCHAR(150)  NOT NULL,
    description     TEXT,
    duration_value  SMALLINT      NOT NULL,
    duration_unit   VARCHAR(5)    NOT NULL,
    study_mode      VARCHAR(15),
    created_at      DATE          NOT NULL DEFAULT CURRENT_DATE,
    closed_at       DATE,

    CONSTRAINT pk_school_program             PRIMARY KEY (program_id),
    CONSTRAINT fk_school_program_graduation  FOREIGN KEY (graduation_id)
        REFERENCES graduation (graduation_id) ON DELETE RESTRICT,
    CONSTRAINT ck_school_program_duration_value  CHECK (duration_value > 0),
    CONSTRAINT ck_school_program_duration_unit   CHECK (duration_unit IN ('DAY', 'WEEK', 'MONTH', 'YEAR')),
    -- NULL allowed: "mode not decided yet". A CHECK is never violated by NULL.
    CONSTRAINT ck_school_program_study_mode      CHECK (study_mode IN ('WORK_STUDY_ONLY', 'FULL_TIME_ONLY', 'MIXED')),
    CONSTRAINT ck_school_program_closed          CHECK (closed_at >= created_at)
);

COMMENT ON TABLE  school_program            IS 'Training program leading to a graduation.';
COMMENT ON COLUMN school_program.study_mode IS 'Study mode; empty = not decided yet.';


CREATE TABLE cohort (
    cohort_id    INTEGER       GENERATED ALWAYS AS IDENTITY,
    program_id   INTEGER       NOT NULL,
    name         VARCHAR(50)   NOT NULL,
    label        VARCHAR(150)  NOT NULL,
    year_num     SMALLINT,
    start_at     DATE          NOT NULL,
    end_at       DATE          NOT NULL,
    -- RM-14: GENERATED column. The database computes it on every write;
    -- any attempt to write it is rejected.
    school_year  VARCHAR(9)    GENERATED ALWAYS AS (
                     EXTRACT(YEAR FROM start_at)::INTEGER::TEXT
                     || '-' ||
                     EXTRACT(YEAR FROM end_at)::INTEGER::TEXT
                 ) STORED,

    CONSTRAINT pk_cohort                 PRIMARY KEY (cohort_id),
    CONSTRAINT fk_cohort_school_program  FOREIGN KEY (program_id)
        REFERENCES school_program (program_id) ON DELETE RESTRICT,
    CONSTRAINT ck_cohort_year_num        CHECK (year_num >= 1),     -- CL-08 (upper bound in V1.1)
    CONSTRAINT ck_cohort_dates           CHECK (end_at > start_at)  -- CL-09
);

COMMENT ON TABLE  cohort             IS 'Cohort: a group of students following a program over a period.';
COMMENT ON COLUMN cohort.year_num    IS 'Year within the program (1st, 2nd...). Empty for programs counted in days or weeks.';
COMMENT ON COLUMN cohort.school_year IS 'Computed school year, e.g. 2026-2027 (RM-14). Never entered.';


-- =============================================================================
--  5. ENROLLMENTS AND ASSIGNMENTS
-- =============================================================================

CREATE TABLE enrollment (
    enrollment_id  INTEGER      GENERATED ALWAYS AS IDENTITY,
    student_id     INTEGER      NOT NULL,
    cohort_id      INTEGER      NOT NULL,
    enrolled_at    DATE         NOT NULL,
    end_at         DATE,
    comments       TEXT,
    status         VARCHAR(10)  NOT NULL DEFAULT 'ACTIVE',
	
    CONSTRAINT pk_enrollment          PRIMARY KEY (enrollment_id),
    CONSTRAINT fk_enrollment_student  FOREIGN KEY (student_id)
					REFERENCES student (student_id) ON DELETE RESTRICT,         -- CL-11 "An enrollment is never deleted."
    CONSTRAINT fk_enrollment_cohort   FOREIGN KEY (cohort_id)
					REFERENCES cohort (cohort_id) ON DELETE RESTRICT,           -- CL-11
    CONSTRAINT ck_enrollment_end      CHECK (end_at > enrolled_at),
    CONSTRAINT ck_enrollment_status   CHECK (status IN ('ACTIVE', 'COMPLETED', 'WITHDRAWN', 'ARCHIVED')),
	
    -- "ACTIVE" if and only if end_at is empty.
    -- Both sides of "=" are booleans: true = true or false = false.
    CONSTRAINT ck_enrollment_status_end  CHECK ((status = 'ACTIVE') = (end_at IS NULL)),

    -- CL-10: no two enrollments of the same student with overlapping periods.
    -- daterange(start, end, '[)'): empty end = open-ended period.
    -- Two active (open-ended) enrollments always overlap: this constraint
    -- therefore ALSO guarantees "only one active enrollment".
    CONSTRAINT ex_enrollment_overlap  EXCLUDE USING
	GIST (	student_id  WITH =,
			daterange(enrolled_at, end_at, '[)')  WITH &&
		)
);

COMMENT ON TABLE  enrollment        IS 'Enrollment of a student in a cohort. Never deleted (CL-11).';
COMMENT ON COLUMN enrollment.end_at IS 'End of the enrollment; empty while it is active.';
COMMENT ON COLUMN enrollment.status	IS 'Enrollment is ACTIVE, COMPLETED, WITHDRAWN or ARCHIVED. But ACTIVE if and only if end_at is empty.';


CREATE TABLE teacher_cohort (
    teacher_id   INTEGER  NOT NULL,
    cohort_id    INTEGER  NOT NULL,
    assigned_at  DATE     NOT NULL DEFAULT CURRENT_DATE,

    -- CL-12: the composite key prevents assigning the same teacher twice.
    CONSTRAINT pk_teacher_cohort          PRIMARY KEY (teacher_id, cohort_id),
    CONSTRAINT fk_teacher_cohort_teacher  FOREIGN KEY (teacher_id)
					REFERENCES teacher (teacher_id) ON DELETE RESTRICT,
    CONSTRAINT fk_teacher_cohort_cohort   FOREIGN KEY (cohort_id)
					REFERENCES cohort (cohort_id) ON DELETE RESTRICT
);

COMMENT ON TABLE teacher_cohort IS 'IsAssignedTo association: assignment of a teacher to a cohort.';


-- =============================================================================
--  6. FOREIGN KEY INDEXES
-- -----------------------------------------------------------------------------
--  PostgreSQL automatically indexes primary keys and UNIQUE constraints, but
--  NOT foreign keys. We index those used in joins that are not already the
--  leading column of an existing key or index.
-- =============================================================================

CREATE INDEX ix_apprentice_contract_student  ON apprentice_contract (student_id);
CREATE INDEX ix_graduation_skill_skill       ON graduation_skill (skill_id);
CREATE INDEX ix_school_program_graduation    ON school_program (graduation_id);
CREATE INDEX ix_cohort_program               ON cohort (program_id);
CREATE INDEX ix_enrollment_cohort            ON enrollment (cohort_id);
CREATE INDEX ix_teacher_cohort_cohort        ON teacher_cohort (cohort_id);

-- End of V1.0
