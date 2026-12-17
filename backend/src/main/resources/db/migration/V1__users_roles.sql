-- =============================================================================
--  INTRAVERSE — Flyway migration V1
--  Module 01 "Users & Roles": tables and declarative constraints
--  Author : Jean-Christophe Gerace
-- -----------------------------------------------------------------------------
--  Source       : MCD and MLD Merise, Module 01 "Users & Roles"
--  DBMS         : PostgreSQL 18 (compatible 16+)
--  Content      : 4 tables (app_users, students, teachers, staff),
--                 primary keys, foreign keys, UNIQUE and CHECK constraints.
--  Out of scope : CL-01 "every user has at least one role" (total
--                 specialization) needs a deferred trigger: later migration.
--
--  Code legend
--    RM-xx  business rule (Domain)
--    CL-xx  logical constraint (MLD)
--
--  Constraint naming convention (helps reading error messages):
--    pk_<table>              primary key
--    fk_<table>_<target>     foreign key
--    uk_<table>_<column>     unique
--    ck_<table>_<rule>       domain constraint (CHECK)
--
--  Flyway rule: once applied, this file must never be modified.
--  Any change goes into a new migration.
-- =============================================================================


-- =============================================================================
--  1. USERS
-- =============================================================================

CREATE TABLE app_users (
    id              INTEGER         GENERATED ALWAYS AS IDENTITY,
    email           VARCHAR(100)    NOT NULL,
    password_hash   VARCHAR(255)    NOT NULL,
    first_name      VARCHAR(100)    NOT NULL,
    last_name       VARCHAR(100)    NOT NULL,
    birth_date      DATE,
    birth_place     VARCHAR(100),
    phone_number    VARCHAR(20),
    address         TEXT,
    postal_code     VARCHAR(10),
    city            VARCHAR(100),
    created_at      TIMESTAMPTZ     NOT NULL DEFAULT now(),
    updated_at      TIMESTAMPTZ,

    CONSTRAINT pk_app_users        PRIMARY KEY (id),
    CONSTRAINT uk_app_users_email  UNIQUE (email),                          -- RM-01

    -- Emails are stored in lowercase: "Camille@x.fr" and "camille@x.fr"
    -- cannot coexist. The format check is deliberately simple (x@y.z).
    CONSTRAINT ck_app_users_email_lower   CHECK (email = lower(email)),
    CONSTRAINT ck_app_users_email_format  CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

COMMENT ON TABLE  app_users               IS 'Persons who log into the intranet. Their roles are stored in students, teachers, staff (RM-02).';
COMMENT ON COLUMN app_users.email         IS 'School email address, unique, stored in lowercase (RM-01).';
COMMENT ON COLUMN app_users.password_hash IS 'Password hash (bcrypt), never the plain-text password.';
COMMENT ON COLUMN app_users.created_at    IS 'Account creation date and time, set by the database.';
COMMENT ON COLUMN app_users.updated_at    IS 'Last profile update, set by the application. Empty until the first update.';


-- =============================================================================
--  2. ROLES (specialization of app_users)
-- =============================================================================
-- Each role's primary key is ALSO a foreign key to app_users:
-- a role cannot exist without its user, and shares the user's id.
-- The specialization is inclusive: one user may hold several roles (RM-02).

CREATE TABLE students (
    id              INTEGER         NOT NULL,
    student_code    VARCHAR(20)     NOT NULL,

    CONSTRAINT pk_students                PRIMARY KEY (id),
    CONSTRAINT fk_students_app_users      FOREIGN KEY (id)
                                          REFERENCES app_users (id) ON DELETE RESTRICT,
    CONSTRAINT uk_students_student_code   UNIQUE (student_code)            -- CL-03
);

COMMENT ON TABLE  students              IS 'Student role of a user (RM-02).';
COMMENT ON COLUMN students.student_code IS 'School registration number. Mandatory and unique (RM-04).';


CREATE TABLE teachers (
    id              INTEGER         NOT NULL,
    teacher_code    VARCHAR(20),

    CONSTRAINT pk_teachers                PRIMARY KEY (id),
    CONSTRAINT fk_teachers_app_users      FOREIGN KEY (id)
                                          REFERENCES app_users (id) ON DELETE RESTRICT,
    -- UNIQUE accepts several NULLs: only filled-in codes must be unique.
    CONSTRAINT uk_teachers_teacher_code   UNIQUE (teacher_code)            -- CL-03
);

COMMENT ON TABLE  teachers              IS 'Teacher role of a user (RM-02).';
COMMENT ON COLUMN teachers.teacher_code IS 'Internal teacher code. Optional, unique when filled in (RM-04).';


CREATE TABLE staff (
    id              INTEGER         NOT NULL,
    staff_code      VARCHAR(20),
    admin_level     VARCHAR(20)     NOT NULL DEFAULT 'STD',

    CONSTRAINT pk_staff                   PRIMARY KEY (id),
    CONSTRAINT fk_staff_app_users         FOREIGN KEY (id)
                                          REFERENCES app_users (id) ON DELETE RESTRICT,
    CONSTRAINT uk_staff_staff_code        UNIQUE (staff_code),             -- CL-03
    CONSTRAINT ck_staff_admin_level       CHECK (admin_level IN ('STD', 'PEDAGO', 'MANAGE', 'SUPADMIN'))  -- CL-02
);

COMMENT ON TABLE  staff             IS 'Staff role of a user (RM-02).';
COMMENT ON COLUMN staff.staff_code  IS 'Internal staff code. Optional, unique when filled in (RM-04).';
COMMENT ON COLUMN staff.admin_level IS 'Administration permission level, one per employee (RM-03, CL-02). STD = no administration rights.';


-- End of Module 01 - Flyway migration V1
