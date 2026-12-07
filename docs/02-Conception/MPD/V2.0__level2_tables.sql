-- =============================================================================
--  INTRAVERSE — Flyway migration V2.0
--  Level 2 "Assessment and follow-up": tables and declarative constraints
-- -----------------------------------------------------------------------------
--  Source       : LDM v0.5.2 (level 2), PDM level 2 v0.1
--  DBMS         : PostgreSQL 18 (compatible 16+)
--  Requires     : V1.0 (student, teacher, cohort, skill)
--  Content      : 11 tables, keys, composite foreign keys, CHECKs.
--  Out of scope : triggers (CL-20 to CL-28) are in V2.1, views in R__views.sql.
--
--  Code legend
--    RM-xx  business rule (Domain v0.2)
--    CL-xx  logical constraint (LDM v0.5.2)
--
--  Naming convention: same as V1.0 (pk_, fk_, uk_, ck_, ix_).
--
--  Flyway rule: once applied, this file must never be modified.
-- =============================================================================


-- =============================================================================
--  1. UNITS AND PROJECTS
-- =============================================================================

CREATE TABLE unit (
    unit_id     INTEGER       GENERATED ALWAYS AS IDENTITY,
    label       VARCHAR(150)  NOT NULL,
    created_at  DATE          NOT NULL DEFAULT CURRENT_DATE,
    closed_at   DATE,

    CONSTRAINT pk_unit         PRIMARY KEY (unit_id),
    CONSTRAINT ck_unit_closed  CHECK (closed_at >= created_at)
);

-- 
COMMENT ON TABLE  unit           IS 'Teaching unit shared by one or more cohorts (e.g. "2nd year common core").';
COMMENT ON COLUMN unit.closed_at IS 'Closing date; empty while the unit is active.';


CREATE TABLE unit_cohort (
    unit_id    INTEGER  NOT NULL,
    cohort_id  INTEGER  NOT NULL,

    CONSTRAINT pk_unit_cohort         PRIMARY KEY (unit_id, cohort_id),
    CONSTRAINT fk_unit_cohort_unit    FOREIGN KEY (unit_id)
        REFERENCES unit (unit_id) ON DELETE RESTRICT,
    CONSTRAINT fk_unit_cohort_cohort  FOREIGN KEY (cohort_id)
        REFERENCES cohort (cohort_id) ON DELETE RESTRICT
);

COMMENT ON TABLE unit_cohort IS 'Gathers association: cohorts of a unit (CL-20 minimums checked in V2.1).';


CREATE TABLE project_lib (
    project_id    INTEGER       GENERATED ALWAYS AS IDENTITY,
    title         VARCHAR(150)  NOT NULL,
    subject       TEXT,
    instructions  TEXT,
    resource_url  VARCHAR(500),

    CONSTRAINT pk_project_lib  PRIMARY KEY (project_id)
);

COMMENT ON TABLE  project_lib              IS 'Project library: a reusable project subject, independent of any cohort.';
COMMENT ON COLUMN project_lib.resource_url IS 'Link to the project resources: full brief, specifications, documentation.';


CREATE TABLE project_lib_skill (
    project_id  INTEGER  NOT NULL,
    skill_id    INTEGER  NOT NULL,

    CONSTRAINT pk_project_lib_skill          PRIMARY KEY (project_id, skill_id),
    CONSTRAINT fk_project_lib_skill_project  FOREIGN KEY (project_id)
        REFERENCES project_lib (project_id) ON DELETE RESTRICT,
    CONSTRAINT fk_project_lib_skill_skill    FOREIGN KEY (skill_id)
        REFERENCES skill (skill_id) ON DELETE RESTRICT
);

COMMENT ON TABLE project_lib_skill IS 'Covers association: skills targeted by a project (CL-21 minimum checked in V2.1).';


CREATE TABLE unit_project (
    unit_project_id  INTEGER      GENERATED ALWAYS AS IDENTITY,
    unit_id          INTEGER      NOT NULL,
    project_id       INTEGER      NOT NULL,
    teacher_id       INTEGER      NOT NULL,
    -- TIMESTAMPTZ, not DATE: the deadline is compared to the submission
    -- time, to the minute (RM-28 "late").
    open_at          TIMESTAMPTZ  NOT NULL,
    deadline         TIMESTAMPTZ  NOT NULL,
    closed_at        TIMESTAMPTZ,

    CONSTRAINT pk_unit_project          PRIMARY KEY (unit_project_id),
    CONSTRAINT fk_unit_project_unit     FOREIGN KEY (unit_id)
        REFERENCES unit (unit_id) ON DELETE RESTRICT,
    CONSTRAINT fk_unit_project_project  FOREIGN KEY (project_id)
        REFERENCES project_lib (project_id) ON DELETE RESTRICT,
    CONSTRAINT fk_unit_project_teacher  FOREIGN KEY (teacher_id)
        REFERENCES teacher (teacher_id) ON DELETE RESTRICT,
    CONSTRAINT ck_unit_project_deadline CHECK (deadline > open_at)
    -- No UNIQUE (unit_id, project_id): a project may be assigned several
    -- times to the same unit (RM-22).
);

COMMENT ON TABLE  unit_project            IS 'A library project assigned to a unit, with its dates and its lead teacher (CL-22 checked in V2.1).';
COMMENT ON COLUMN unit_project.deadline   IS 'Submission deadline. A later submission is still accepted, flagged as late (RM-28).';
COMMENT ON COLUMN unit_project.closed_at  IS 'Closing time; empty while the project is running.';


-- =============================================================================
--  2. GROUPS
-- =============================================================================

CREATE TABLE project_group (
    group_id         INTEGER       GENERATED ALWAYS AS IDENTITY,
    unit_project_id  INTEGER       NOT NULL,
    label            VARCHAR(100)  NOT NULL,
    created_at       TIMESTAMPTZ   NOT NULL DEFAULT now(),

    CONSTRAINT pk_project_group               PRIMARY KEY (group_id),
    CONSTRAINT fk_project_group_unit_project  FOREIGN KEY (unit_project_id)
        REFERENCES unit_project (unit_project_id) ON DELETE RESTRICT,
    -- Redundant as a uniqueness rule (group_id alone is unique), but REQUIRED
    -- as the target of the composite foreign key in group_student.
    CONSTRAINT uk_project_group_group_unit_project  UNIQUE (group_id, unit_project_id)
);

COMMENT ON TABLE project_group IS 'Group of students working on one assigned project. Named project_group because GROUP is an SQL reserved word.';


CREATE TABLE group_student (
    group_id         INTEGER  NOT NULL,
    unit_project_id  INTEGER  NOT NULL,
    student_id       INTEGER  NOT NULL,

    CONSTRAINT pk_group_student          PRIMARY KEY (group_id, student_id),
    -- COMPOSITE foreign key: the (group, project) pair copied here must exist
    -- as such in project_group. The copy of unit_project_id can never be wrong.
    CONSTRAINT fk_group_student_group    FOREIGN KEY (group_id, unit_project_id)
        REFERENCES project_group (group_id, unit_project_id) ON DELETE RESTRICT,
    CONSTRAINT fk_group_student_student  FOREIGN KEY (student_id)
        REFERENCES student (student_id) ON DELETE RESTRICT,
    -- CL-23: thanks to the reliable copy above, this key forbids a student
    -- from being in two groups of the same assigned project.
    CONSTRAINT uk_group_student_unit_project_student  UNIQUE (unit_project_id, student_id)
);

COMMENT ON TABLE  group_student                 IS 'Includes association: members of a group (CL-23, CL-24 checked in V2.1).';
COMMENT ON COLUMN group_student.unit_project_id IS 'Controlled copy of project_group.unit_project_id (composite foreign key), used by the CL-23 unique key.';


-- =============================================================================
--  3. DEPOSITS AND SUBMISSION
-- =============================================================================

CREATE TABLE deposit (
    deposit_id      INTEGER       GENERATED ALWAYS AS IDENTITY,
    group_id        INTEGER       NOT NULL,
    deposited_by    INTEGER       NOT NULL,
    version_num     SMALLINT      NOT NULL,			-- auto-incrément : trigger
    deposited_at    TIMESTAMPTZ   NOT NULL DEFAULT now(),
    repository_url  VARCHAR(500),
    archive_path    VARCHAR(500),
    comment         TEXT,

    CONSTRAINT pk_deposit                PRIMARY KEY (deposit_id),
    CONSTRAINT fk_deposit_project_group  FOREIGN KEY (group_id)
        REFERENCES project_group (group_id) ON DELETE RESTRICT,
    -- CL-25: COMPOSITE foreign key to the group composition. The pair
    -- (group, author) must exist in group_student: only a member can deposit.
    CONSTRAINT fk_deposit_group_student  FOREIGN KEY (group_id, deposited_by)
        REFERENCES group_student (group_id, student_id) ON DELETE RESTRICT,
    CONSTRAINT ck_deposit_version_num    CHECK (version_num >= 1),
    -- No two "version 3" for the same group: if two students deposit at the
    -- same instant, the second insert is rejected.
    CONSTRAINT uk_deposit_group_version  UNIQUE (group_id, version_num),
    -- Target of the composite foreign key in submitted_for_eval.
    CONSTRAINT uk_deposit_deposit_group  UNIQUE (deposit_id, group_id),
    -- At least one of the two is filled in (both are allowed).
    CONSTRAINT ck_deposit_content        CHECK (num_nonnulls(repository_url, archive_path) >= 1)
);

COMMENT ON TABLE  deposit              IS 'One version of a group''s work. Never modified nor deleted (CL-25, checked in V2.1).';
COMMENT ON COLUMN deposit.archive_path IS 'Path of the uploaded archive. The file itself is stored outside the database.';


CREATE TABLE submitted_for_eval (
    submission_id  INTEGER      GENERATED ALWAYS AS IDENTITY,
    group_id       INTEGER      NOT NULL,
    deposit_id     INTEGER      NOT NULL,
    evaluated_by   INTEGER,
    submitted_at   TIMESTAMPTZ  NOT NULL DEFAULT now(),
    evaluated_at   TIMESTAMPTZ,
    feedback       TEXT,
    published_at   TIMESTAMPTZ,

    CONSTRAINT pk_submitted_for_eval            PRIMARY KEY (submission_id),
    CONSTRAINT fk_submitted_for_eval_group      FOREIGN KEY (group_id)
        REFERENCES project_group (group_id) ON DELETE RESTRICT,
    -- CL-26: the chosen deposit belongs to the submitting group.
    CONSTRAINT fk_submitted_for_eval_deposit    FOREIGN KEY (deposit_id, group_id)
        REFERENCES deposit (deposit_id, group_id) ON DELETE RESTRICT,
    CONSTRAINT fk_submitted_for_eval_teacher    FOREIGN KEY (evaluated_by)
        REFERENCES teacher (teacher_id) ON DELETE RESTRICT,
    -- CL-26: one submission per group.
    CONSTRAINT uk_submitted_for_eval_group      UNIQUE (group_id),
    CONSTRAINT uk_submitted_for_eval_deposit    UNIQUE (deposit_id),
    -- Implications "A => B" are written "NOT A OR B":
    -- CL-28: evaluated  =>  an evaluator is set.
    CONSTRAINT ck_submitted_for_eval_evaluator  CHECK (evaluated_at IS NULL OR evaluated_by IS NOT NULL),
    -- CL-29: published  =>  evaluated, and not before the evaluation.
    CONSTRAINT ck_submitted_for_eval_published  CHECK (published_at IS NULL
                                                       OR (evaluated_at IS NOT NULL AND published_at >= evaluated_at))
);

COMMENT ON TABLE  submitted_for_eval              IS 'Final submission of a group, sent for assessment. "Late" is not stored: submitted_at > unit_project.deadline (RM-28).';
COMMENT ON COLUMN submitted_for_eval.evaluated_at IS 'Set when every targeted skill is graded (CL-28, checked in V2.1).';
COMMENT ON COLUMN submitted_for_eval.published_at IS 'Set when the assessment becomes visible to the students.';


-- =============================================================================
--  4. ASSESSMENT
-- =============================================================================

CREATE TABLE evaluation (
    submission_id  INTEGER       NOT NULL,
    skill_id       INTEGER       NOT NULL,
    -- NUMERIC = exact decimal (no floating-point rounding). 4 digits, 2 after
    -- the decimal point: 0.00 to 99.99, restricted to 0-20 by the CHECK.
    grade          NUMERIC(4,2)  NOT NULL,

    -- CL-27: one grade per skill and per submission.
    CONSTRAINT pk_evaluation             PRIMARY KEY (submission_id, skill_id),
    CONSTRAINT fk_evaluation_submission  FOREIGN KEY (submission_id)
        REFERENCES submitted_for_eval (submission_id) ON DELETE RESTRICT,
    CONSTRAINT fk_evaluation_skill       FOREIGN KEY (skill_id)
        REFERENCES skill (skill_id) ON DELETE RESTRICT,
    CONSTRAINT ck_evaluation_grade       CHECK (grade BETWEEN 0 AND 20)
);

COMMENT ON TABLE  evaluation       IS 'Evaluates association: grade of one skill for one submission. Stored once for the group; each member inherits it.';
COMMENT ON COLUMN evaluation.grade IS 'Grade out of 20, common to all group members.';


-- =============================================================================
--  5. STUDENT FOLLOW-UP
-- =============================================================================

CREATE TABLE follow_up_note (
    note_id     INTEGER      GENERATED ALWAYS AS IDENTITY,
    student_id  INTEGER      NOT NULL,
    teacher_id  INTEGER      NOT NULL,
    written_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ,
    content     TEXT         NOT NULL,

    CONSTRAINT pk_follow_up_note          PRIMARY KEY (note_id),
    CONSTRAINT fk_follow_up_note_student  FOREIGN KEY (student_id)
        REFERENCES student (student_id) ON DELETE RESTRICT,
    CONSTRAINT fk_follow_up_note_teacher  FOREIGN KEY (teacher_id)
        REFERENCES teacher (teacher_id) ON DELETE RESTRICT,
    CONSTRAINT ck_follow_up_note_updated  CHECK (updated_at >= written_at)
);

COMMENT ON TABLE  follow_up_note            IS 'Written appraisal of a student by a teacher.';
COMMENT ON COLUMN follow_up_note.updated_at IS 'Last modification; empty until the note is modified.';


-- =============================================================================
--  6. FOREIGN KEY INDEXES
-- -----------------------------------------------------------------------------
--  Same rule as V1.0: index the foreign keys used in joins that are not
--  already the leading column of an existing key or index.
-- =============================================================================

CREATE INDEX ix_unit_cohort_cohort            ON unit_cohort (cohort_id);
CREATE INDEX ix_project_lib_skill_skill       ON project_lib_skill (skill_id);
CREATE INDEX ix_unit_project_unit             ON unit_project (unit_id);
CREATE INDEX ix_unit_project_project          ON unit_project (project_id);
CREATE INDEX ix_unit_project_teacher          ON unit_project (teacher_id);
CREATE INDEX ix_project_group_unit_project    ON project_group (unit_project_id);
CREATE INDEX ix_group_student_student         ON group_student (student_id);
CREATE INDEX ix_submitted_for_eval_evaluator  ON submitted_for_eval (evaluated_by);
CREATE INDEX ix_evaluation_skill              ON evaluation (skill_id);
CREATE INDEX ix_follow_up_note_student        ON follow_up_note (student_id);
CREATE INDEX ix_follow_up_note_teacher        ON follow_up_note (teacher_id);

-- End of V2.0
