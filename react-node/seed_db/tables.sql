-- =====================================================
-- School Management System - Database Schema
-- =====================================================
-- This file contains CREATE TABLE statements for all
-- tables used in the School Management System backend.
-- 
-- Usage: psql -d school_mgmt -f tables.sql
-- =====================================================

-- Enable UUID extension if needed (for future use)
-- CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- 1. ROLES TABLE
-- =====================================================
-- Stores user roles (Admin, Teacher, Student, etc.)
CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    is_editable BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 2. USERS TABLE
-- =====================================================
-- Main user accounts table (admin, staff, teachers, students)
CREATE TABLE IF NOT EXISTS users (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255),
    email VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE RESTRICT,
    reporter_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    is_active BOOLEAN NOT NULL DEFAULT false,
    is_email_verified BOOLEAN NOT NULL DEFAULT false,
    last_login TIMESTAMP,
    status_last_reviewed_dt TIMESTAMP,
    status_last_reviewer_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_dt TIMESTAMP
);

-- =====================================================
-- 3. USER_PROFILES TABLE
-- =====================================================
-- Extended user profile information
CREATE TABLE IF NOT EXISTS user_profiles (
    user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    phone VARCHAR(20),
    gender VARCHAR(20),
    dob DATE,
    -- Student-specific fields
    class_name VARCHAR(100),
    section_name VARCHAR(50),
    roll INTEGER,
    admission_dt DATE,
    -- Staff-specific fields
    join_dt DATE,
    marital_status VARCHAR(20),
    qualification TEXT,
    experience TEXT,
    -- Address fields
    current_address TEXT,
    permanent_address TEXT,
    -- Family/Guardian information
    father_name VARCHAR(255),
    father_phone VARCHAR(20),
    mother_name VARCHAR(255),
    mother_phone VARCHAR(20),
    guardian_name VARCHAR(255),
    guardian_phone VARCHAR(20),
    relation_of_guardian VARCHAR(100),
    -- Emergency contact (for staff)
    emergency_phone VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 4. USER_REFRESH_TOKENS TABLE
-- =====================================================
-- Stores JWT refresh tokens for authentication
CREATE TABLE IF NOT EXISTS user_refresh_tokens (
    id SERIAL PRIMARY KEY,
    token TEXT NOT NULL UNIQUE,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 5. ACCESS_CONTROLS TABLE
-- =====================================================
-- Defines API endpoints and menu items with access control
CREATE TABLE IF NOT EXISTS access_controls (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    path VARCHAR(500) NOT NULL,
    parent_path VARCHAR(500),
    hierarchy_id INTEGER,
    type VARCHAR(50) NOT NULL CHECK (type IN ('api', 'ui')),
    method VARCHAR(10) CHECK (method IN ('GET', 'POST', 'PUT', 'DELETE', 'PATCH')),
    icon VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 6. PERMISSIONS TABLE
-- =====================================================
-- Maps roles to access controls (many-to-many relationship)
CREATE TABLE IF NOT EXISTS permissions (
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    access_control_id INTEGER NOT NULL REFERENCES access_controls(id) ON DELETE CASCADE,
    type VARCHAR(50),
    PRIMARY KEY (role_id, access_control_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 7. CLASSES TABLE
-- =====================================================
-- Stores academic classes/grades
CREATE TABLE IF NOT EXISTS classes (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    sections TEXT, -- JSON array or comma-separated section names
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 8. SECTIONS TABLE
-- =====================================================
-- Stores class sections (A, B, C, etc.)
CREATE TABLE IF NOT EXISTS sections (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 9. CLASS_TEACHERS TABLE
-- =====================================================
-- Maps teachers to classes and sections
CREATE TABLE IF NOT EXISTS class_teachers (
    id SERIAL PRIMARY KEY,
    class_name VARCHAR(100) NOT NULL,
    section_name VARCHAR(50) NOT NULL,
    teacher_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(class_name, section_name, teacher_id)
);

-- =====================================================
-- 10. DEPARTMENTS TABLE
-- =====================================================
-- Stores organizational departments for staff
CREATE TABLE IF NOT EXISTS departments (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 11. NOTICE_STATUS TABLE
-- =====================================================
-- Lookup table for notice statuses
CREATE TABLE IF NOT EXISTS notice_status (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    alias VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 12. NOTICES TABLE
-- =====================================================
-- Stores system notices and announcements
CREATE TABLE IF NOT EXISTS notices (
    id SERIAL PRIMARY KEY,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    status INTEGER NOT NULL REFERENCES notice_status(id) ON DELETE RESTRICT,
    author_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    reviewer_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    reviewed_dt TIMESTAMP,
    recipient_type VARCHAR(50) NOT NULL CHECK (recipient_type IN ('all', 'role', 'specific', 'EV', 'SP')),
    recipient_role_id INTEGER REFERENCES roles(id) ON DELETE SET NULL,
    recipient_first_field TEXT,
    created_dt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_dt TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 13. NOTICE_RECIPIENT_TYPES TABLE
-- =====================================================
-- Configures how notices are distributed to different roles
CREATE TABLE IF NOT EXISTS notice_recipient_types (
    id SERIAL PRIMARY KEY,
    role_id INTEGER NOT NULL REFERENCES roles(id) ON DELETE CASCADE,
    primary_dependent_name VARCHAR(255),
    primary_dependent_select TEXT, -- SQL query string for selecting recipients
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 14. LEAVE_POLICIES TABLE
-- =====================================================
-- Defines leave policies (Annual Leave, Sick Leave, etc.)
CREATE TABLE IF NOT EXISTS leave_policies (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 15. LEAVE_STATUS TABLE
-- =====================================================
-- Lookup table for leave request statuses
CREATE TABLE IF NOT EXISTS leave_status (
    id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 16. USER_LEAVE_POLICY TABLE
-- =====================================================
-- Maps users to leave policies (many-to-many relationship)
CREATE TABLE IF NOT EXISTS user_leave_policy (
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    leave_policy_id INTEGER NOT NULL REFERENCES leave_policies(id) ON DELETE CASCADE,
    PRIMARY KEY (user_id, leave_policy_id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================================
-- 17. USER_LEAVES TABLE
-- =====================================================
-- Stores leave requests and approvals
CREATE TABLE IF NOT EXISTS user_leaves (
    id SERIAL PRIMARY KEY,
    user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    leave_policy_id INTEGER NOT NULL REFERENCES leave_policies(id) ON DELETE RESTRICT,
    from_dt DATE NOT NULL,
    to_dt DATE NOT NULL,
    note TEXT,
    status INTEGER NOT NULL REFERENCES leave_status(id) ON DELETE RESTRICT,
    submitted_dt TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_dt TIMESTAMP,
    approved_dt TIMESTAMP,
    approver_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT valid_date_range CHECK (to_dt >= from_dt)
);

-- =====================================================
-- INDEXES FOR PERFORMANCE
-- =====================================================

-- Users table indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role_id ON users(role_id);
CREATE INDEX IF NOT EXISTS idx_users_reporter_id ON users(reporter_id);
CREATE INDEX IF NOT EXISTS idx_users_is_active ON users(is_active);
CREATE INDEX IF NOT EXISTS idx_users_is_email_verified ON users(is_email_verified);

-- User refresh tokens indexes
CREATE INDEX IF NOT EXISTS idx_user_refresh_tokens_user_id ON user_refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_user_refresh_tokens_expires_at ON user_refresh_tokens(expires_at);
CREATE INDEX IF NOT EXISTS idx_user_refresh_tokens_token ON user_refresh_tokens(token);

-- Permissions indexes
CREATE INDEX IF NOT EXISTS idx_permissions_role_id ON permissions(role_id);
CREATE INDEX IF NOT EXISTS idx_permissions_access_control_id ON permissions(access_control_id);

-- Access controls indexes
CREATE INDEX IF NOT EXISTS idx_access_controls_type ON access_controls(type);
CREATE INDEX IF NOT EXISTS idx_access_controls_path ON access_controls(path);
CREATE INDEX IF NOT EXISTS idx_access_controls_method ON access_controls(method);

-- Notices indexes
CREATE INDEX IF NOT EXISTS idx_notices_author_id ON notices(author_id);
CREATE INDEX IF NOT EXISTS idx_notices_status ON notices(status);
CREATE INDEX IF NOT EXISTS idx_notices_recipient_type ON notices(recipient_type);
CREATE INDEX IF NOT EXISTS idx_notices_recipient_role_id ON notices(recipient_role_id);
CREATE INDEX IF NOT EXISTS idx_notices_created_dt ON notices(created_dt);

-- Notice recipient types indexes
CREATE INDEX IF NOT EXISTS idx_notice_recipient_types_role_id ON notice_recipient_types(role_id);

-- User leaves indexes
CREATE INDEX IF NOT EXISTS idx_user_leaves_user_id ON user_leaves(user_id);
CREATE INDEX IF NOT EXISTS idx_user_leaves_leave_policy_id ON user_leaves(leave_policy_id);
CREATE INDEX IF NOT EXISTS idx_user_leaves_status ON user_leaves(status);
CREATE INDEX IF NOT EXISTS idx_user_leaves_from_dt ON user_leaves(from_dt);
CREATE INDEX IF NOT EXISTS idx_user_leaves_to_dt ON user_leaves(to_dt);
CREATE INDEX IF NOT EXISTS idx_user_leaves_approver_id ON user_leaves(approver_id);

-- User leave policy indexes
CREATE INDEX IF NOT EXISTS idx_user_leave_policy_user_id ON user_leave_policy(user_id);
CREATE INDEX IF NOT EXISTS idx_user_leave_policy_leave_policy_id ON user_leave_policy(leave_policy_id);

-- Class teachers indexes
CREATE INDEX IF NOT EXISTS idx_class_teachers_teacher_id ON class_teachers(teacher_id);
CREATE INDEX IF NOT EXISTS idx_class_teachers_class_section ON class_teachers(class_name, section_name);

-- User profiles indexes
CREATE INDEX IF NOT EXISTS idx_user_profiles_class_section ON user_profiles(class_name, section_name);
CREATE INDEX IF NOT EXISTS idx_user_profiles_roll ON user_profiles(roll);

-- =====================================================
-- TRIGGERS FOR UPDATED_AT TIMESTAMP
-- =====================================================

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to tables with updated_at column
CREATE TRIGGER update_roles_updated_at BEFORE UPDATE ON roles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_profiles_updated_at BEFORE UPDATE ON user_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_access_controls_updated_at BEFORE UPDATE ON access_controls
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_classes_updated_at BEFORE UPDATE ON classes
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_sections_updated_at BEFORE UPDATE ON sections
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_class_teachers_updated_at BEFORE UPDATE ON class_teachers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_departments_updated_at BEFORE UPDATE ON departments
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_notices_updated_at BEFORE UPDATE ON notices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_notice_recipient_types_updated_at BEFORE UPDATE ON notice_recipient_types
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_leave_policies_updated_at BEFORE UPDATE ON leave_policies
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_leaves_updated_at BEFORE UPDATE ON user_leaves
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- =====================================================
-- COMMENTS FOR DOCUMENTATION
-- =====================================================

COMMENT ON TABLE roles IS 'User roles in the system (Admin, Teacher, Student, etc.)';
COMMENT ON TABLE users IS 'Main user accounts table for all system users';
COMMENT ON TABLE user_profiles IS 'Extended profile information for users';
COMMENT ON TABLE user_refresh_tokens IS 'JWT refresh tokens for authentication';
COMMENT ON TABLE access_controls IS 'API endpoints and menu items with access control';
COMMENT ON TABLE permissions IS 'Role-permission mappings (many-to-many)';
COMMENT ON TABLE classes IS 'Academic classes/grades';
COMMENT ON TABLE sections IS 'Class sections (A, B, C, etc.)';
COMMENT ON TABLE class_teachers IS 'Teacher assignments to classes and sections';
COMMENT ON TABLE departments IS 'Organizational departments for staff';
COMMENT ON TABLE notice_status IS 'Lookup table for notice statuses';
COMMENT ON TABLE notices IS 'System notices and announcements';
COMMENT ON TABLE notice_recipient_types IS 'Notice recipient configurations for different roles';
COMMENT ON TABLE leave_policies IS 'Leave policy definitions (Annual, Sick, etc.)';
COMMENT ON TABLE leave_status IS 'Lookup table for leave request statuses';
COMMENT ON TABLE user_leave_policy IS 'User-policy associations (many-to-many)';
COMMENT ON TABLE user_leaves IS 'Leave requests and approvals';

-- =====================================================
-- END OF SCHEMA
-- =====================================================
