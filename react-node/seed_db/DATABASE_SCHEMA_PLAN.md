# Database Schema Analysis & SQL Creation Plan

## Overview
This document provides a comprehensive analysis of all database tables used in the School Management System backend application, based on code analysis of controllers and repositories.

---

## Table Inventory

Based on code analysis, the following tables are used in the application:

### 1. **users** (Core User Table)
**Purpose**: Stores all user accounts (admin, staff, teachers, students)

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR/TEXT)
- `email` (VARCHAR, UNIQUE)
- `password` (VARCHAR - stores Argon2 hashed passwords)
- `role_id` (INTEGER, FOREIGN KEY → roles.id)
- `reporter_id` (INTEGER, FOREIGN KEY → users.id, nullable - for hierarchy)
- `is_active` (BOOLEAN, default: false)
- `is_email_verified` (BOOLEAN, default: false)
- `last_login` (TIMESTAMP, nullable)
- `status_last_reviewed_dt` (TIMESTAMP, nullable)
- `status_last_reviewer_id` (INTEGER, FOREIGN KEY → users.id, nullable)
- `created_at` (TIMESTAMP)
- `updated_at` (TIMESTAMP)
- `updated_dt` (TIMESTAMP, nullable - appears in some queries)

**References Found In**:
- `auth-repository.js`, `students-repository.js`, `staffs-repository.js`, `account-repository.js`, `register-route.js`

---

### 2. **user_profiles** (Extended User Information)
**Purpose**: Stores additional profile information for users

**Columns Identified**:
- `user_id` (PRIMARY KEY, INTEGER, FOREIGN KEY → users.id)
- `phone` (VARCHAR, nullable)
- `gender` (VARCHAR/ENUM, nullable)
- `dob` (DATE, nullable - date of birth)
- `class_name` (VARCHAR, nullable - for students)
- `section_name` (VARCHAR, nullable - for students)
- `roll` (INTEGER, nullable - for students)
- `admission_dt` (DATE, nullable - admission date for students)
- `join_dt` (DATE, nullable - join date for staff)
- `marital_status` (VARCHAR, nullable - for staff)
- `qualification` (VARCHAR/TEXT, nullable - for staff)
- `experience` (VARCHAR/TEXT, nullable - for staff)
- `current_address` (TEXT, nullable)
- `permanent_address` (TEXT, nullable)
- `father_name` (VARCHAR, nullable)
- `father_phone` (VARCHAR, nullable)
- `mother_name` (VARCHAR, nullable)
- `mother_phone` (VARCHAR, nullable)
- `guardian_name` (VARCHAR, nullable)
- `guardian_phone` (VARCHAR, nullable)
- `relation_of_guardian` (VARCHAR, nullable)
- `emergency_phone` (VARCHAR, nullable - for staff)

**References Found In**:
- `students-repository.js`, `staffs-repository.js`, `account-repository.js`

---

### 3. **user_refresh_tokens** (JWT Refresh Tokens)
**Purpose**: Stores refresh tokens for JWT authentication

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `token` (VARCHAR/TEXT, UNIQUE)
- `user_id` (INTEGER, FOREIGN KEY → users.id)
- `expires_at` (TIMESTAMP)

**References Found In**:
- `auth-repository.js`, `insert-refresh-token.js`

---

### 4. **roles** (User Roles)
**Purpose**: Defines system roles (Admin, Teacher, Student, etc.)

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR, UNIQUE)
- `is_active` (BOOLEAN, default: true)
- `is_editable` (BOOLEAN, default: true - some roles like Admin may not be editable)

**References Found In**:
- `rp-repository.js`, `auth-repository.js`, `students-repository.js`, `staffs-repository.js`

**Note**: Role IDs appear to be:
- 1 = Admin
- 2 = Teacher
- 3 = Student

---

### 5. **access_controls** (API/Menu Access Controls)
**Purpose**: Defines API endpoints and menu items with access control

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR)
- `path` (VARCHAR - API path or menu path)
- `parent_path` (VARCHAR, nullable - for hierarchical menus)
- `hierarchy_id` (INTEGER, nullable - for menu hierarchy)
- `type` (VARCHAR/ENUM - likely 'api' or 'ui')
- `method` (VARCHAR - HTTP method: GET, POST, PUT, DELETE, nullable for UI items)
- `icon` (VARCHAR, nullable - for UI menu items)

**References Found In**:
- `access-control-repository.js`, `auth-repository.js`, `rp-repository.js`

---

### 6. **permissions** (Role-Permission Mappings)
**Purpose**: Maps roles to access controls (many-to-many relationship)

**Columns Identified**:
- `role_id` (INTEGER, FOREIGN KEY → roles.id, PRIMARY KEY part)
- `access_control_id` (INTEGER, FOREIGN KEY → access_controls.id, PRIMARY KEY part)
- `type` (VARCHAR, nullable - may duplicate access_controls.type)

**References Found In**:
- `rp-repository.js`, `auth-repository.js`, `access-control-repository.js`

**Note**: Composite PRIMARY KEY on (role_id, access_control_id) based on ON CONFLICT usage

---

### 7. **classes** (Academic Classes)
**Purpose**: Stores class/grade information

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR - e.g., "Grade 10", "Class 5")
- `sections` (TEXT/JSON/ARRAY - stores section names, appears to be array-like)

**References Found In**:
- `classes-repository.js`

---

### 8. **sections** (Class Sections)
**Purpose**: Stores section information (A, B, C, etc.)

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR - e.g., "A", "B", "Section 1")

**References Found In**:
- `section-repository.js`

---

### 9. **class_teachers** (Class-Teacher Assignments)
**Purpose**: Maps teachers to classes and sections

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `class_name` (VARCHAR)
- `section_name` (VARCHAR)
- `teacher_id` (INTEGER, FOREIGN KEY → users.id)

**References Found In**:
- `class-teacher-repository.js`

---

### 10. **departments** (Organizational Departments)
**Purpose**: Stores department information for staff

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR)

**References Found In**:
- `department-repository.js`

---

### 11. **notices** (System Notices/Announcements)
**Purpose**: Stores notices and announcements

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `title` (VARCHAR/TEXT)
- `description` (TEXT)
- `status` (INTEGER, FOREIGN KEY → notice_status.id)
- `author_id` (INTEGER, FOREIGN KEY → users.id)
- `reviewer_id` (INTEGER, FOREIGN KEY → users.id, nullable)
- `reviewed_dt` (TIMESTAMP, nullable)
- `recipient_type` (VARCHAR - e.g., "all", "role", "specific")
- `recipient_role_id` (INTEGER, FOREIGN KEY → roles.id, nullable)
- `recipient_first_field` (VARCHAR/TEXT, nullable - for specific recipients)
- `created_dt` (TIMESTAMP)
- `updated_dt` (TIMESTAMP, nullable)

**References Found In**:
- `notices-repository.js`

---

### 12. **notice_status** (Notice Status Lookup)
**Purpose**: Lookup table for notice statuses

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL/INTEGER)
- `name` (VARCHAR - e.g., "draft", "pending", "published", "rejected")
- `alias` (VARCHAR - short name)

**References Found In**:
- `notices-repository.js`

**Note**: Status IDs appear to be:
- 1 = Draft/Pending
- 2 = Pending Review
- 3 = Published/Approved
- (possibly 4 = Rejected)

---

### 13. **notice_recipient_types** (Notice Recipient Configurations)
**Purpose**: Configures how notices are distributed to different roles

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `role_id` (INTEGER, FOREIGN KEY → roles.id)
- `primary_dependent_name` (VARCHAR - name of dependent field)
- `primary_dependent_select` (TEXT - SQL query string for selecting recipients)

**References Found In**:
- `notices-repository.js`

---

### 14. **leave_policies** (Leave Policy Definitions)
**Purpose**: Defines leave policies (Annual Leave, Sick Leave, etc.)

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `name` (VARCHAR - e.g., "Annual Leave", "Sick Leave")
- `is_active` (BOOLEAN, default: true)

**References Found In**:
- `leave-repository.js`

---

### 15. **user_leave_policy** (User-Policy Associations)
**Purpose**: Maps users to leave policies (many-to-many)

**Columns Identified**:
- `user_id` (INTEGER, FOREIGN KEY → users.id, PRIMARY KEY part)
- `leave_policy_id` (INTEGER, FOREIGN KEY → leave_policies.id, PRIMARY KEY part)

**References Found In**:
- `leave-repository.js`

**Note**: Composite PRIMARY KEY on (user_id, leave_policy_id) based on ON CONFLICT usage

---

### 16. **user_leaves** (Leave Requests)
**Purpose**: Stores leave requests and approvals

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL)
- `user_id` (INTEGER, FOREIGN KEY → users.id)
- `leave_policy_id` (INTEGER, FOREIGN KEY → leave_policies.id)
- `from_dt` (DATE)
- `to_dt` (DATE)
- `note` (TEXT, nullable)
- `status` (INTEGER, FOREIGN KEY → leave_status.id)
- `submitted_dt` (TIMESTAMP)
- `updated_dt` (TIMESTAMP, nullable)
- `approved_dt` (TIMESTAMP, nullable)
- `approver_id` (INTEGER, FOREIGN KEY → users.id, nullable)

**References Found In**:
- `leave-repository.js`

---

### 17. **leave_status** (Leave Status Lookup)
**Purpose**: Lookup table for leave request statuses

**Columns Identified**:
- `id` (PRIMARY KEY, SERIAL/INTEGER)
- `name` (VARCHAR - e.g., "pending", "approved", "rejected")

**References Found In**:
- `leave-repository.js`

**Note**: Status IDs appear to be:
- 1 = Pending
- 2 = Approved
- (possibly 3 = Rejected)

---

## Stored Procedures/Functions

The following database functions are referenced but need to be created:

### 1. **student_add_update(payload JSONB)**
**Purpose**: Handles insert/update operations for students
**Referenced In**: `students-repository.js`
**Returns**: Student record

### 2. **staff_add_update(payload JSONB)**
**Purpose**: Handles insert/update operations for staff
**Referenced In**: `staffs-repository.js`
**Returns**: Staff record

### 3. **get_notices(user_id INTEGER)**
**Purpose**: Retrieves notices for a specific user based on their role and permissions
**Referenced In**: `notices-repository.js`
**Returns**: JSON/JSONB array of notices

### 4. **get_dashboard_data(user_id INTEGER)**
**Purpose**: Aggregates dashboard data for a user
**Referenced In**: `dashboard-repository.js`
**Returns**: JSON/JSONB object with dashboard statistics

---

## SQL Files Creation Plan

### Phase 1: Create `tables.sql`
This file will contain:
1. CREATE TABLE statements for all 17 tables
2. PRIMARY KEY constraints
3. FOREIGN KEY constraints
4. UNIQUE constraints
5. CHECK constraints (where applicable)
6. INDEXES for performance
7. DEFAULT values
8. NOT NULL constraints

### Phase 2: Create `seed-db.sql`
This file will contain:
1. INSERT statements for lookup tables:
   - `roles` (Admin, Teacher, Student)
   - `notice_status` (Draft, Pending, Published, Rejected)
   - `leave_status` (Pending, Approved, Rejected)
   - `access_controls` (initial API endpoints and menu items)
   - `sections` (common sections: A, B, C, etc.)
   - `departments` (common departments)
   - `classes` (sample classes)
   - `leave_policies` (Annual Leave, Sick Leave, etc.)

2. INSERT statements for initial admin user
3. INSERT statements for permissions (admin role gets all permissions)
4. Sample data for testing (optional)

### Phase 3: Create Stored Procedures/Functions
This file will contain:
1. `student_add_update()` function
2. `staff_add_update()` function
3. `get_notices()` function
4. `get_dashboard_data()` function

---

## Next Steps

1. ✅ **COMPLETED**: Analyze all repository files
2. ✅ **COMPLETED**: Create comprehensive table list
3. ✅ **COMPLETED**: Identify stored procedures
4. ⏳ **PENDING**: Create `tables.sql` with CREATE TABLE statements
5. ⏳ **PENDING**: Create `seed-db.sql` with initial data
6. ⏳ **PENDING**: Create stored procedures/functions SQL file

---

## Notes

- Some columns may have different names in different queries (e.g., `updated_at` vs `updated_dt`). Need to standardize.
- The `sections` column in `classes` table appears to store array-like data. PostgreSQL supports ARRAY type.
- Some relationships are self-referential (e.g., `users.reporter_id` → `users.id`).
- Composite primary keys are used in junction tables (`permissions`, `user_leave_policy`).
- The application uses PostgreSQL-specific features (JSONB, ARRAY types, stored procedures).
