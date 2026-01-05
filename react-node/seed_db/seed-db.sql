-- =====================================================
-- School Management System - Seed Data
-- =====================================================
-- This file contains initial data for the School
-- Management System database.
-- 
-- Usage: psql -d school_mgmt -f seed-db.sql
-- 
-- Note: Run tables.sql first before running this file
-- =====================================================

-- =====================================================
-- 1. ROLES - Insert default roles
-- =====================================================
-- Role IDs are hardcoded in the application:
-- 1 = Admin
-- 2 = Teacher
-- 3 = Student

INSERT INTO roles (id, name, is_active, is_editable) VALUES
(1, 'Admin', true, false),
(2, 'Teacher', true, true),
(3, 'Student', true, true)
ON CONFLICT (id) DO NOTHING;

-- Reset sequence to ensure next role gets ID 4
SELECT setval('roles_id_seq', (SELECT MAX(id) FROM roles));

-- =====================================================
-- 2. NOTICE_STATUS - Insert notice statuses
-- =====================================================
-- Status IDs used in code:
-- 1 = Draft/Pending
-- 2 = Pending Review
-- 3 = Published/Approved
-- 4 = Rejected (if needed)

INSERT INTO notice_status (id, name, alias) VALUES
(1, 'Draft', 'draft'),
(2, 'Pending Review', 'pending'),
(3, 'Published', 'published'),
(4, 'Rejected', 'rejected')
ON CONFLICT (id) DO NOTHING;

-- Reset sequence
SELECT setval('notice_status_id_seq', (SELECT MAX(id) FROM notice_status));

-- =====================================================
-- 3. LEAVE_STATUS - Insert leave statuses
-- =====================================================
-- Status IDs used in code:
-- 1 = Pending
-- 2 = Approved
-- 3 = Rejected (if needed)

INSERT INTO leave_status (id, name) VALUES
(1, 'Pending'),
(2, 'Approved'),
(3, 'Rejected')
ON CONFLICT (id) DO NOTHING;

-- Reset sequence
SELECT setval('leave_status_id_seq', (SELECT MAX(id) FROM leave_status));

-- =====================================================
-- 4. SECTIONS - Insert common sections
-- =====================================================
INSERT INTO sections (name) VALUES
('A'),
('B'),
('C'),
('D'),
('E')
ON CONFLICT (name) DO NOTHING;

-- =====================================================
-- 5. DEPARTMENTS - Insert common departments
-- =====================================================
INSERT INTO departments (name) VALUES
('Administration'),
('Academic'),
('Science'),
('Mathematics'),
('English'),
('Social Studies'),
('Physical Education'),
('Arts'),
('IT Support'),
('Finance'),
('Human Resources')
ON CONFLICT (name) DO NOTHING;

-- =====================================================
-- 6. CLASSES - Insert sample classes
-- =====================================================
INSERT INTO classes (name, sections) VALUES
('Grade 1', '["A", "B", "C"]'),
('Grade 2', '["A", "B", "C"]'),
('Grade 3', '["A", "B", "C"]'),
('Grade 4', '["A", "B", "C"]'),
('Grade 5', '["A", "B", "C"]'),
('Grade 6', '["A", "B", "C"]'),
('Grade 7', '["A", "B", "C"]'),
('Grade 8', '["A", "B", "C"]'),
('Grade 9', '["A", "B", "C"]'),
('Grade 10', '["A", "B", "C"]'),
('Grade 11', '["A", "B", "C"]'),
('Grade 12', '["A", "B", "C"]')
ON CONFLICT (name) DO NOTHING;

-- =====================================================
-- 7. LEAVE_POLICIES - Insert leave policies
-- =====================================================
INSERT INTO leave_policies (name, is_active) VALUES
('Annual Leave', true),
('Sick Leave', true),
('Family Leave', true),
('Study Leave', true),
('Personal Leave', true),
('Emergency Leave', true)
ON CONFLICT (name) DO NOTHING;

-- =====================================================
-- 8. USERS - Insert default admin user
-- =====================================================
-- Default admin credentials:
-- Email: admin@school-admin.com
-- Password: 3OU4zn3q6Zh9
-- 
-- Password hash generated using Argon2id

INSERT INTO users (id, name, email, password, role_id, is_active, is_email_verified, created_at, updated_at) VALUES
(1, 'System Administrator', 'admin@school-admin.com', '$argon2id$v=19$m=65536,t=3,p=4$tv1g8mTSC4QmVQqfAYsDnw$vRkTk6hTRnCzq019hpr6E/QdFQBNn3T4RYafPWPzF+E', 1, true, true, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
ON CONFLICT (id) DO UPDATE
SET 
    name = EXCLUDED.name,
    email = EXCLUDED.email,
    password = EXCLUDED.password,
    role_id = EXCLUDED.role_id,
    is_active = EXCLUDED.is_active,
    is_email_verified = EXCLUDED.is_email_verified,
    updated_at = CURRENT_TIMESTAMP;

-- Reset sequence
SELECT setval('users_id_seq', (SELECT MAX(id) FROM users));

-- =====================================================
-- 9. ACCESS_CONTROLS - Insert API endpoints and UI menus
-- =====================================================
-- Based on routes in v1.js and frontend routes

-- Dashboard
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Dashboard', '/app', NULL, 1, 'ui', NULL, 'dashboard')
ON CONFLICT DO NOTHING;

-- Students Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Students', '/app/students', NULL, 2, 'ui', NULL, 'students'),
('Get All Students', '/api/v1/students', NULL, NULL, 'api', 'GET', NULL),
('Get Student Detail', '/api/v1/students/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Student', '/api/v1/students', NULL, NULL, 'api', 'POST', NULL),
('Update Student', '/api/v1/students/:id', NULL, NULL, 'api', 'PUT', NULL),
('Update Student Status', '/api/v1/students/:id/status', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Staff Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Staff', '/app/staffs', NULL, 3, 'ui', NULL, 'staff'),
('Get All Staffs', '/api/v1/staffs', NULL, NULL, 'api', 'GET', NULL),
('Get Staff Detail', '/api/v1/staffs/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Staff', '/api/v1/staffs', NULL, NULL, 'api', 'POST', NULL),
('Update Staff', '/api/v1/staffs/:id', NULL, NULL, 'api', 'PUT', NULL),
('Update Staff Status', '/api/v1/staffs/:id/status', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Classes Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Classes', '/app/classes', NULL, 4, 'ui', NULL, 'academics'),
('Get All Classes', '/api/v1/classes', NULL, NULL, 'api', 'GET', NULL),
('Get Class Detail', '/api/v1/classes/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Class', '/api/v1/classes', NULL, NULL, 'api', 'POST', NULL),
('Update Class', '/api/v1/classes/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Class', '/api/v1/classes/:id', NULL, NULL, 'api', 'DELETE', NULL)
ON CONFLICT DO NOTHING;

-- Sections Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Sections', '/app/sections', NULL, 5, 'ui', NULL, NULL),
('Get All Sections', '/api/v1/sections', NULL, NULL, 'api', 'GET', NULL),
('Get Section Detail', '/api/v1/sections/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Section', '/api/v1/sections', NULL, NULL, 'api', 'POST', NULL),
('Update Section', '/api/v1/sections/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Section', '/api/v1/sections/:id', NULL, NULL, 'api', 'DELETE', NULL)
ON CONFLICT DO NOTHING;

-- Class Teachers Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Class Teachers', '/app/class-teachers', NULL, 6, 'ui', NULL, NULL),
('Get All Class Teachers', '/api/v1/class-teachers', NULL, NULL, 'api', 'GET', NULL),
('Get All Teachers', '/api/v1/teachers', NULL, NULL, 'api', 'GET', NULL),
('Get Class Teacher Detail', '/api/v1/class-teachers/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Class Teacher', '/api/v1/class-teachers', NULL, NULL, 'api', 'POST', NULL),
('Update Class Teacher', '/api/v1/class-teachers/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Class Teacher', '/api/v1/class-teachers/:id', NULL, NULL, 'api', 'DELETE', NULL)
ON CONFLICT DO NOTHING;

-- Departments Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Departments', '/app/departments', NULL, 7, 'ui', NULL, NULL),
('Get All Departments', '/api/v1/departments', NULL, NULL, 'api', 'GET', NULL),
('Get Department Detail', '/api/v1/departments/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Department', '/api/v1/departments', NULL, NULL, 'api', 'POST', NULL),
('Update Department', '/api/v1/departments/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Department', '/api/v1/departments/:id', NULL, NULL, 'api', 'DELETE', NULL)
ON CONFLICT DO NOTHING;

-- Notices Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Notices', '/app/notices', NULL, 8, 'ui', NULL, 'communication'),
('Get All Notices', '/api/v1/notices', NULL, NULL, 'api', 'GET', NULL),
('Get Notice Detail', '/api/v1/notices/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Notice', '/api/v1/notices', NULL, NULL, 'api', 'POST', NULL),
('Update Notice', '/api/v1/notices/:id', NULL, NULL, 'api', 'PUT', NULL),
('Update Notice Status', '/api/v1/notices/:id/status', NULL, NULL, 'api', 'POST', NULL),
('Get Notice Recipients', '/api/v1/notices/recipients', NULL, NULL, 'api', 'GET', NULL),
('Manage Notices', '/app/notices/manage', NULL, NULL, 'ui', NULL, NULL)
ON CONFLICT DO NOTHING;

-- Leave Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Leave', '/app/leave', NULL, 9, 'ui', NULL, 'leave'),
('Define Leave Policies', '/app/leave/define', NULL, NULL, 'ui', NULL, 'annualLeave'),
('My Leave Requests', '/app/leave/request', NULL, NULL, 'ui', NULL, NULL),
('Pending Leave Requests', '/app/leave/pending', NULL, NULL, 'ui', NULL, NULL),
('Get Leave Policies', '/api/v1/leave/policies', NULL, NULL, 'api', 'GET', NULL),
('Add Leave Policy', '/api/v1/leave/policies', NULL, NULL, 'api', 'POST', NULL),
('Update Leave Policy', '/api/v1/leave/policies/:id', NULL, NULL, 'api', 'PUT', NULL),
('Get My Leave Policy', '/api/v1/leave/my-policy', NULL, NULL, 'api', 'GET', NULL),
('Get Users by Policy', '/api/v1/leave/policies/:id/users', NULL, NULL, 'api', 'GET', NULL),
('Update Policy Users', '/api/v1/leave/policies/:id/users', NULL, NULL, 'api', 'PUT', NULL),
('Enable/Disable Policy', '/api/v1/leave/policies/:id/status', NULL, NULL, 'api', 'POST', NULL),
('Delete User from Policy', '/api/v1/leave/policies/:id/users/:userId', NULL, NULL, 'api', 'DELETE', NULL),
('Get Leave Requests', '/api/v1/leave/requests', NULL, NULL, 'api', 'GET', NULL),
('Create Leave Request', '/api/v1/leave/requests', NULL, NULL, 'api', 'POST', NULL),
('Update Leave Request', '/api/v1/leave/requests/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Leave Request', '/api/v1/leave/requests/:id', NULL, NULL, 'api', 'DELETE', NULL),
('Get Pending Requests', '/api/v1/leave/requests/pending', NULL, NULL, 'api', 'GET', NULL),
('Approve Leave Request', '/api/v1/leave/requests/:id/approve', NULL, NULL, 'api', 'POST', NULL),
('Reject Leave Request', '/api/v1/leave/requests/:id/reject', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Roles and Permissions Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Roles & Permissions', '/app/roles-and-permissions', NULL, 10, 'ui', NULL, 'rolesAndPermissions'),
('Get All Roles', '/api/v1/roles', NULL, NULL, 'api', 'GET', NULL),
('Get Role Detail', '/api/v1/roles/:id', NULL, NULL, 'api', 'GET', NULL),
('Add Role', '/api/v1/roles', NULL, NULL, 'api', 'POST', NULL),
('Update Role', '/api/v1/roles/:id', NULL, NULL, 'api', 'PUT', NULL),
('Update Role Status', '/api/v1/roles/:id/status', NULL, NULL, 'api', 'POST', NULL),
('Get Role Permissions', '/api/v1/roles/:id/permissions', NULL, NULL, 'api', 'GET', NULL),
('Update Role Permissions', '/api/v1/roles/:id/permissions', NULL, NULL, 'api', 'PUT', NULL),
('Get Users by Role', '/api/v1/roles/:id/users', NULL, NULL, 'api', 'GET', NULL),
('Switch User Role', '/api/v1/roles/switch', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Access Controls Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Access Controls', '/app/access-controls', NULL, 11, 'ui', NULL, 'systemSetting'),
('Get All Access Controls', '/api/v1/access-controls', NULL, NULL, 'api', 'GET', NULL),
('Add Access Control', '/api/v1/access-controls', NULL, NULL, 'api', 'POST', NULL),
('Update Access Control', '/api/v1/access-controls/:id', NULL, NULL, 'api', 'PUT', NULL),
('Delete Access Control', '/api/v1/access-controls/:id', NULL, NULL, 'api', 'DELETE', NULL)
ON CONFLICT DO NOTHING;

-- Account Management
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Account Settings', '/app/account', NULL, 12, 'ui', NULL, 'accountSetting'),
('Get Account Detail', '/api/v1/account', NULL, NULL, 'api', 'GET', NULL),
('Change Password', '/api/v1/account/password', NULL, NULL, 'api', 'PUT', NULL),
('Verify Email', '/api/v1/account/verify-email', NULL, NULL, 'api', 'POST', NULL),
('Resend Email Verification', '/api/v1/account/resend-verification', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Authentication endpoints (public, but included for completeness)
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Login', '/api/v1/auth/login', NULL, NULL, 'api', 'POST', NULL),
('Logout', '/api/v1/auth/logout', NULL, NULL, 'api', 'POST', NULL),
('Refresh Token', '/api/v1/auth/refresh', NULL, NULL, 'api', 'GET', NULL),
('Register', '/api/v1/auth/register', NULL, NULL, 'api', 'POST', NULL),
('Setup Password', '/api/v1/auth/setup-password', NULL, NULL, 'api', 'POST', NULL),
('Resend Password Setup', '/api/v1/auth/resend-pwd-setup', NULL, NULL, 'api', 'POST', NULL),
('Reset Password', '/api/v1/auth/reset-password', NULL, NULL, 'api', 'POST', NULL)
ON CONFLICT DO NOTHING;

-- Dashboard API
INSERT INTO access_controls (name, path, parent_path, hierarchy_id, type, method, icon) VALUES
('Get Dashboard Data', '/api/v1/dashboard', NULL, NULL, 'api', 'GET', NULL)
ON CONFLICT DO NOTHING;

-- =====================================================
-- 10. PERMISSIONS - Grant all permissions to Admin role
-- =====================================================
-- Admin (role_id = 1) gets access to all access controls
INSERT INTO permissions (role_id, access_control_id, type)
SELECT 1, id, type
FROM access_controls
ON CONFLICT (role_id, access_control_id) DO NOTHING;

-- =====================================================
-- 11. NOTICE_RECIPIENT_TYPES - Insert default recipient types
-- =====================================================
-- These configure how notices are distributed to different roles
-- The primary_dependent_select can contain SQL queries for filtering

-- For Admin role (if needed)
INSERT INTO notice_recipient_types (role_id, primary_dependent_name, primary_dependent_select) VALUES
(1, 'All Admins', 'SELECT id, name, email FROM users WHERE role_id = 1 AND is_active = true')
ON CONFLICT DO NOTHING;

-- For Teacher role
INSERT INTO notice_recipient_types (role_id, primary_dependent_name, primary_dependent_select) VALUES
(2, 'All Teachers', 'SELECT id, name, email FROM users WHERE role_id = 2 AND is_active = true')
ON CONFLICT DO NOTHING;

-- For Student role
INSERT INTO notice_recipient_types (role_id, primary_dependent_name, primary_dependent_select) VALUES
(3, 'All Students', 'SELECT id, name, email FROM users WHERE role_id = 3 AND is_active = true')
ON CONFLICT DO NOTHING;

-- =====================================================
-- VERIFICATION QUERIES (Optional - for testing)
-- =====================================================
-- Uncomment to verify seed data:

-- SELECT 'Roles' as table_name, COUNT(*) as count FROM roles
-- UNION ALL
-- SELECT 'Users', COUNT(*) FROM users
-- UNION ALL
-- SELECT 'Notice Status', COUNT(*) FROM notice_status
-- UNION ALL
-- SELECT 'Leave Status', COUNT(*) FROM leave_status
-- UNION ALL
-- SELECT 'Sections', COUNT(*) FROM sections
-- UNION ALL
-- SELECT 'Departments', COUNT(*) FROM departments
-- UNION ALL
-- SELECT 'Classes', COUNT(*) FROM classes
-- UNION ALL
-- SELECT 'Leave Policies', COUNT(*) FROM leave_policies
-- UNION ALL
-- SELECT 'Access Controls', COUNT(*) FROM access_controls
-- UNION ALL
-- SELECT 'Permissions', COUNT(*) FROM permissions
-- UNION ALL
-- SELECT 'Notice Recipient Types', COUNT(*) FROM notice_recipient_types;

-- =====================================================
-- END OF SEED DATA
-- =====================================================
