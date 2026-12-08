-- ============================================
-- INTRAVERSE - DATABASE SCHEMA
-- ============================================

-- Author: Loriana Diano
-- Database: PostgreSQL
-- Version: 2.0

-- ============================================
-- MODULE 01 - USERS & ROLES
-- ============================================

-- Table: users
CREATE TABLE users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    lastname VARCHAR(100) NOT NULL,
    firstname VARCHAR(100) NOT NULL,
    birth_date DATE NOT NULL,
    birth_place VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(300) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,

    CONSTRAINT users_email_lower   CHECK (email = lower(email)),
    CONSTRAINT users_email_format  CHECK (email ~ '^[^@\s]+@[^@\s]+\.[^@\s]+$')
);

-- Table: roles
CREATE TABLE roles (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    admin_type VARCHAR(50),

    UNIQUE NULLS NOT DISTINCT (name, admin_type)
);

-- Table: user_roles
CREATE TABLE user_roles (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (role_id) REFERENCES roles(id),

    UNIQUE (user_id, role_id)
);

-- ============================================
-- MODULE 02 - SCHOOL ORGANIZATION
-- ============================================

-- Table: campuses
CREATE TABLE campuses (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(255) NOT NULL,
    postal_code VARCHAR(10) NOT NULL
);

-- Table: school_programs
CREATE TABLE school_programs (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- Table: classes
CREATE TABLE classes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    speciality VARCHAR(100),
    year SMALLINT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    campus_id INTEGER NOT NULL,
    program_id INTEGER NOT NULL,

    FOREIGN KEY (campus_id) REFERENCES campuses(id),
    FOREIGN KEY (program_id) REFERENCES school_programs(id),

    CHECK (end_date >= start_date)
);

-- Table: enrollments
CREATE TABLE enrollments (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    start_date DATE NOT NULL,
    end_date DATE,
    status VARCHAR(50) NOT NULL,
    user_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (class_id) REFERENCES classes(id),

    CHECK (end_date >= start_date),

    UNIQUE (user_id, class_id, start_date)
);

-- Table: teacher_classes
CREATE TABLE teacher_classes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,

    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (class_id) REFERENCES classes(id),

    UNIQUE (user_id, class_id)
);

-- Table: apprenticeship_contracts
CREATE TABLE apprenticeship_contracts (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    contract_number VARCHAR(100) NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    terminated_at DATE,
    user_id INTEGER NOT NULL,

    FOREIGN KEY (user_id) REFERENCES users(id),

    CHECK (end_date >= start_date),
    CHECK (
        terminated_at >= start_date
        AND terminated_at <= end_date
    )
);

-- ============================================
-- MODULE 03 - CERTIFICATIONS & SKILLS
-- ============================================

-- Table: certifications
CREATE TABLE certifications (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    level VARCHAR(20),
    start_date DATE,
    end_date DATE,

    CHECK (end_date >= start_date)
);

-- Table: skills
CREATE TABLE skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL UNIQUE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    parent_id INTEGER,

    FOREIGN KEY (parent_id) REFERENCES skills(id),

    CHECK (parent_id != id)
);

-- Table: program_certifications
CREATE TABLE program_certifications (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    program_id INTEGER NOT NULL,
    certification_id INTEGER NOT NULL,

    FOREIGN KEY (program_id) REFERENCES school_programs(id),
    FOREIGN KEY (certification_id) REFERENCES certifications(id),

    UNIQUE (program_id, certification_id)
);

-- Table: program_skills
CREATE TABLE program_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    program_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (program_id) REFERENCES school_programs(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),

    UNIQUE (program_id, skill_id)
);

-- Table: certification_skills
CREATE TABLE certification_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    certification_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (certification_id) REFERENCES certifications(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),

    UNIQUE (certification_id, skill_id)
);

-- ============================================
-- MODULE 04 - PROJECTS & GROUPS
-- ============================================

-- Table: projects
CREATE TABLE projects (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    min_members INTEGER NOT NULL,
    max_members INTEGER NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,

    CHECK (min_members >= 1),
    CHECK (max_members >= min_members)
);

-- Table: projects_assignments
CREATE TABLE projects_assignments (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    publication_date TIMESTAMPTZ,
    start_date TIMESTAMPTZ NOT NULL,
    deadline TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL,
    audience VARCHAR(50) NOT NULL,
    project_id INTEGER NOT NULL,
    teacher_id INTEGER NOT NULL,

    FOREIGN KEY (project_id) REFERENCES projects(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),

    CHECK (deadline >= start_date)
);

-- Table: projects_groups
CREATE TABLE projects_groups (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    status VARCHAR(50) NOT NULL,
    validated_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    assignment_id INTEGER NOT NULL,
    creator_id INTEGER NOT NULL,

    FOREIGN KEY (assignment_id) REFERENCES projects_assignments(id),
    FOREIGN KEY (creator_id) REFERENCES users(id)
);

-- Table: project_skills
CREATE TABLE project_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    project_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (project_id) REFERENCES projects(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),

    UNIQUE (project_id, skill_id)
);

-- Table: assignment_classes
CREATE TABLE assignment_classes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    assignment_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,

    FOREIGN KEY (assignment_id) REFERENCES projects_assignments(id),
    FOREIGN KEY (class_id) REFERENCES classes(id),

    UNIQUE (assignment_id, class_id)
);

-- Table: groups_users
CREATE TABLE groups_users (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    group_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,

    FOREIGN KEY (group_id) REFERENCES projects_groups(id),
    FOREIGN KEY (student_id) REFERENCES users(id),

    UNIQUE (group_id, student_id)
);

-- ============================================
-- MODULE 05 - SUBMISSIONS & EVALUATIONS
-- ============================================

-- Table: submissions
CREATE TABLE submissions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    repository_url VARCHAR(500) NOT NULL,
    comment TEXT,
    group_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,

    FOREIGN KEY (group_id) REFERENCES projects_groups(id),
    FOREIGN KEY (student_id) REFERENCES users(id)
);

-- Table: evaluations
CREATE TABLE evaluations (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    grade NUMERIC(4,2),
    comment TEXT,
    type VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    evaluated_at TIMESTAMPTZ,
    published_at TIMESTAMPTZ,
    group_id INTEGER NOT NULL,
    submission_id INTEGER,
    teacher_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,

    FOREIGN KEY (group_id) REFERENCES projects_groups(id),
    FOREIGN KEY (submission_id) REFERENCES submissions(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),
    FOREIGN KEY (student_id) REFERENCES users(id),

    CHECK (grade BETWEEN 0 AND 20),
    CHECK (published_at >= evaluated_at)
);

-- Table: evaluation_skills
CREATE TABLE evaluation_skills (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    validation_level INTEGER NOT NULL,
    comment TEXT,
    evaluation_id INTEGER NOT NULL,
    skill_id INTEGER NOT NULL,

    FOREIGN KEY (evaluation_id) REFERENCES evaluations(id),
    FOREIGN KEY (skill_id) REFERENCES skills(id),

    CHECK (validation_level BETWEEN 1 AND 3),
    UNIQUE (evaluation_id, skill_id)
);

-- ============================================
-- MODULE 06 - PROJECT REPORTS
-- ============================================

-- Table: project_reports
CREATE TABLE project_reports (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    comment TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,
    group_id INTEGER NOT NULL,
    teacher_id INTEGER NOT NULL,

    FOREIGN KEY (group_id) REFERENCES projects_groups(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),

    CHECK (updated_at >= created_at)
);

-- ============================================
-- MODULE 07 - ATTENDANCE & ABSENCES
-- ============================================

-- Table: attendances
CREATE TABLE attendances (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    status VARCHAR(50) NOT NULL,
    checked_at TIMESTAMPTZ,
    session_id INTEGER NOT NULL,
    student_id INTEGER NOT NULL,
    teacher_id INTEGER,

    FOREIGN KEY (student_id) REFERENCES users(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),

    UNIQUE (session_id, student_id)
);

-- Table: absences
CREATE TABLE absences (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    start_date TIMESTAMPTZ NOT NULL,
    end_date TIMESTAMPTZ NOT NULL,
    reason VARCHAR(255) NOT NULL,
    status VARCHAR(50) NOT NULL,
    comment TEXT,
    declared_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    validated_at TIMESTAMPTZ,
    student_id INTEGER NOT NULL,
    validated_by INTEGER,

    FOREIGN KEY (student_id) REFERENCES users(id),
    FOREIGN KEY (validated_by) REFERENCES users(id),

    CHECK (end_date >= start_date),
    CHECK (validated_at >= declared_at)
);

-- Table: supporting_documents
CREATE TABLE supporting_documents (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    file_name VARCHAR(255) NOT NULL,
    file_url VARCHAR(500) NOT NULL,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    absence_id INTEGER NOT NULL,

    FOREIGN KEY (absence_id) REFERENCES absences(id)
);

-- ============================================
-- MODULE 08 - LOGS
-- ============================================

-- Table: logs
CREATE TABLE logs (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    started_at TIMESTAMPTZ NOT NULL,
    ended_at TIMESTAMPTZ,
    mac_address VARCHAR(17),
    source VARCHAR(50) NOT NULL,
    student_id INTEGER NOT NULL,

    FOREIGN KEY (student_id) REFERENCES users(id),

    CHECK (ended_at >= started_at)
);

-- Table: logs_adjustments
CREATE TABLE logs_adjustments (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    date DATE NOT NULL,
    duration INTEGER NOT NULL,
    reason TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    student_id INTEGER NOT NULL,
    authorized_by INTEGER NOT NULL,

    FOREIGN KEY (student_id) REFERENCES users(id),
    FOREIGN KEY (authorized_by) REFERENCES users(id),

    CHECK (duration <> 0)
);

-- ============================================
-- MODULE 09 - SUPPORT & TICKETS
-- ============================================

-- Table: tickets
CREATE TABLE tickets (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subject VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    category VARCHAR(50) NOT NULL,
    priority VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,
    closed_at TIMESTAMPTZ,
    creator_id INTEGER NOT NULL,
    assigned_to INTEGER,

    FOREIGN KEY (creator_id) REFERENCES users(id),
    FOREIGN KEY (assigned_to) REFERENCES users(id),

    CHECK (updated_at >= created_at),
    CHECK (closed_at >= created_at)
);

-- Table: tickets_messages
CREATE TABLE tickets_messages (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    message TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,
    ticket_id INTEGER NOT NULL,
    author_id INTEGER NOT NULL,

    FOREIGN KEY (ticket_id) REFERENCES tickets(id),
    FOREIGN KEY (author_id) REFERENCES users(id),

    CHECK (updated_at >= created_at)
);

-- ============================================
-- MODULE 10 - CALENDARS & SESSIONS
-- ============================================

-- Table: calendars
CREATE TABLE calendars (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description TEXT,
    color VARCHAR(7)
);

-- Table: classrooms
CREATE TABLE classrooms (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    building VARCHAR(150),
    capacity INTEGER NOT NULL,
    campus_id INTEGER NOT NULL,

    FOREIGN KEY (campus_id) REFERENCES campuses(id),

    CHECK (capacity > 0)
);

-- Table: sessions
CREATE TABLE sessions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    type VARCHAR(50) NOT NULL,
    status VARCHAR(50) NOT NULL,
    mode VARCHAR(50) NOT NULL,
    start_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_date DATE NOT NULL,
    end_time TIME NOT NULL,
    meeting_url VARCHAR(500),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ,
    classroom_id INTEGER,

    FOREIGN KEY (classroom_id) REFERENCES classrooms(id),

    CHECK ((end_date + end_time) > (start_date + start_time)),
    CHECK (updated_at >= created_at)
);

-- Table: calendars_classes
CREATE TABLE calendars_classes (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    calendar_id INTEGER NOT NULL,
    class_id INTEGER NOT NULL,

    FOREIGN KEY (calendar_id) REFERENCES calendars(id),
    FOREIGN KEY (class_id) REFERENCES classes(id),

    UNIQUE (calendar_id, class_id)
);

-- Table: calendars_sessions
CREATE TABLE calendars_sessions (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    calendar_id INTEGER NOT NULL,
    session_id INTEGER NOT NULL,

    FOREIGN KEY (calendar_id) REFERENCES calendars(id),
    FOREIGN KEY (session_id) REFERENCES sessions(id),

    UNIQUE (calendar_id, session_id)
);

-- Table: sessions_teachers
CREATE TABLE sessions_teachers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    session_id INTEGER NOT NULL,
    teacher_id INTEGER NOT NULL,

    FOREIGN KEY (session_id) REFERENCES sessions(id),
    FOREIGN KEY (teacher_id) REFERENCES users(id),

    UNIQUE (session_id, teacher_id)
);

-- ============================================
-- CROSS-MODULE FOREIGN KEYS
-- ============================================

-- Module 07 -> Module 10
ALTER TABLE attendances
ADD FOREIGN KEY (session_id) REFERENCES sessions(id);
