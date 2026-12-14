-- =============================================================================
-- INTRAVERSE - DATABASE MIGRATION
-- =============================================================================
-- Module: 02 - School Organisation
-- Author: Loriana Diano
-- Database: PostgreSQL
-- Model reference: MLD v0.6.0
-- Migration: V2 (proposed)
-- Dependencies: None outside this module
-- Description: Academic structure, qualifications, skills, campuses,
--              and cohorts. Cross-module tables are deferred to V2.1.
-- =============================================================================

-- Table: campuses
-- Stores the physical locations of the school.
CREATE TABLE campuses (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    postal_code VARCHAR(10) NOT NULL
);

-- Table: qualifications
-- Stores RNCP qualifications and school-specific certifications.
CREATE TABLE qualifications (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    type VARCHAR(50) NOT NULL,
    rncp_code VARCHAR(20) UNIQUE,
    custom_code VARCHAR(20) UNIQUE,
    label VARCHAR(150) NOT NULL,
    description TEXT,
    avail_since DATE,
    avail_until DATE,
    integrated_at DATE,
    level SMALLINT,

    -- Exactly one qualification code must be provided.
    CHECK (num_nonnulls(rncp_code, custom_code) = 1),
    CHECK (avail_until >= avail_since)
);

-- Table: skills
-- Stores skills and their optional hierarchical parent.
CREATE TABLE skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    label VARCHAR(150) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    parent_id INTEGER,

    FOREIGN KEY (parent_id) REFERENCES skills(id),
    CHECK (parent_id <> id)
);

-- Table: school_programs
-- Stores training programs leading to a qualification.
CREATE TABLE school_programs (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    label VARCHAR(150) NOT NULL,
    speciality VARCHAR(100),
    description TEXT,
    duration_value SMALLINT NOT NULL,
    duration_unit VARCHAR(5) NOT NULL,
    study_mode VARCHAR(15),
    created_at DATE NOT NULL DEFAULT CURRENT_DATE,
    closed_at DATE,
    qualification_id INTEGER NOT NULL,

    FOREIGN KEY (qualification_id) REFERENCES qualifications(id),
    CHECK (duration_value > 0),
    CHECK (duration_unit IN ('DAY', 'WEEK', 'MONTH', 'YEAR')),
    CHECK (study_mode IN ('WORK_STUDY_ONLY', 'FULL_TIME_ONLY', 'MIXED')),
    CHECK (closed_at >= created_at)
);

-- Table: qualification_skills
-- Links qualifications to their required skills.
CREATE TABLE qualification_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    qualification_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (qualification_id) REFERENCES qualifications(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),
    UNIQUE (qualification_id, skill_id)
);

-- Table: school_programs_skills
-- Links training programs to the skills they teach.
CREATE TABLE school_programs_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    school_program_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (school_program_id) REFERENCES school_programs(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),
    UNIQUE (school_program_id, skill_id)
);

-- Table: cohorts
-- Stores student cohorts associated with a campus and a training program.
CREATE TABLE cohorts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    label VARCHAR(150) NOT NULL,
    year_num SMALLINT,
    start_at DATE NOT NULL,
    end_at DATE NOT NULL,
    campus_id INTEGER NOT NULL,
    school_program_id INTEGER NOT NULL,

    FOREIGN KEY (campus_id) REFERENCES campuses(id),
    FOREIGN KEY (school_program_id) REFERENCES school_programs(id),
    CHECK (year_num >= 1),
    CHECK (end_at > start_at)
);

-- =============================================================================
-- END OF MODULE 02 - SCHOOL ORGANISATION
-- =============================================================================
