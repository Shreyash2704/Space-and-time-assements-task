# Database Tables Inventory

## Quick Reference: All Tables in the Application

This document provides a quick reference of all database tables identified through code analysis.

---

## Core Tables (17 Total)

| # | Table Name | Purpose | Key Relationships |
|---|------------|----------|-------------------|
| 1 | `users` | Main user accounts | → roles, self-referential (reporter_id) |
| 2 | `user_profiles` | Extended user information | → users (1:1) |
| 3 | `user_refresh_tokens` | JWT refresh tokens | → users |
| 4 | `roles` | User roles (Admin, Teacher, Student) | ← users, ← permissions |
| 5 | `access_controls` | API endpoints & menu items | ← permissions |
| 6 | `permissions` | Role-permission mappings | → roles, → access_controls |
| 7 | `classes` | Academic classes/grades | - |
| 8 | `sections` | Class sections (A, B, C) | - |
| 9 | `class_teachers` | Teacher-class assignments | → users (teacher) |
| 10 | `departments` | Organizational departments | - |
| 11 | `notices` | System notices/announcements | → users (author, reviewer), → roles, → notice_status |
| 12 | `notice_status` | Notice status lookup | ← notices |
| 13 | `notice_recipient_types` | Notice recipient configurations | → roles |
| 14 | `leave_policies` | Leave policy definitions | ← user_leave_policy, ← user_leaves |
| 15 | `user_leave_policy` | User-policy associations | → users, → leave_policies |
| 16 | `user_leaves` | Leave requests | → users, → leave_policies, → leave_status |
| 17 | `leave_status` | Leave status lookup | ← user_leaves |

---

## Table Details

### 1. users
**Primary Key**: `id`  
**Foreign Keys**: 
- `role_id` → `roles.id`
- `reporter_id` → `users.id` (self-referential)
- `status_last_reviewer_id` → `users.id`

**Key Columns**: id, name, email, password, role_id, reporter_id, is_active, is_email_verified, last_login, created_at, updated_at

---

### 2. user_profiles
**Primary Key**: `user_id`  
**Foreign Keys**: 
- `user_id` → `users.id`

**Key Columns**: user_id, phone, gender, dob, class_name, section_name, roll, admission_dt, join_dt, marital_status, qualification, experience, addresses, family info

---

### 3. user_refresh_tokens
**Primary Key**: `id`  
**Foreign Keys**: 
- `user_id` → `users.id`

**Key Columns**: id, token, user_id, expires_at

---

### 4. roles
**Primary Key**: `id`  
**Key Columns**: id, name, is_active, is_editable

**Known Role IDs**:
- 1 = Admin
- 2 = Teacher  
- 3 = Student

---

### 5. access_controls
**Primary Key**: `id`  
**Key Columns**: id, name, path, parent_path, hierarchy_id, type, method, icon

**Types**: 'api' or 'ui'

---

### 6. permissions
**Primary Key**: `(role_id, access_control_id)` (Composite)  
**Foreign Keys**: 
- `role_id` → `roles.id`
- `access_control_id` → `access_controls.id`

**Key Columns**: role_id, access_control_id, type

---

### 7. classes
**Primary Key**: `id`  
**Key Columns**: id, name, sections (ARRAY/TEXT)

---

### 8. sections
**Primary Key**: `id`  
**Key Columns**: id, name

---

### 9. class_teachers
**Primary Key**: `id`  
**Foreign Keys**: 
- `teacher_id` → `users.id`

**Key Columns**: id, class_name, section_name, teacher_id

---

### 10. departments
**Primary Key**: `id`  
**Key Columns**: id, name

---

### 11. notices
**Primary Key**: `id`  
**Foreign Keys**: 
- `author_id` → `users.id`
- `reviewer_id` → `users.id`
- `status` → `notice_status.id`
- `recipient_role_id` → `roles.id`

**Key Columns**: id, title, description, status, author_id, reviewer_id, reviewed_dt, recipient_type, recipient_role_id, recipient_first_field, created_dt, updated_dt

---

### 12. notice_status
**Primary Key**: `id`  
**Key Columns**: id, name, alias

**Known Status IDs**:
- 1 = Draft/Pending
- 2 = Pending Review
- 3 = Published/Approved
- (possibly 4 = Rejected)

---

### 13. notice_recipient_types
**Primary Key**: `id`  
**Foreign Keys**: 
- `role_id` → `roles.id`

**Key Columns**: id, role_id, primary_dependent_name, primary_dependent_select

---

### 14. leave_policies
**Primary Key**: `id`  
**Key Columns**: id, name, is_active

---

### 15. user_leave_policy
**Primary Key**: `(user_id, leave_policy_id)` (Composite)  
**Foreign Keys**: 
- `user_id` → `users.id`
- `leave_policy_id` → `leave_policies.id`

**Key Columns**: user_id, leave_policy_id

---

### 16. user_leaves
**Primary Key**: `id`  
**Foreign Keys**: 
- `user_id` → `users.id`
- `leave_policy_id` → `leave_policies.id`
- `status` → `leave_status.id`
- `approver_id` → `users.id`

**Key Columns**: id, user_id, leave_policy_id, from_dt, to_dt, note, status, submitted_dt, updated_dt, approved_dt, approver_id

---

### 17. leave_status
**Primary Key**: `id`  
**Key Columns**: id, name

**Known Status IDs**:
- 1 = Pending
- 2 = Approved
- (possibly 3 = Rejected)

---

## Stored Procedures/Functions Required

1. **student_add_update(payload JSONB)** - Handles student insert/update
2. **staff_add_update(payload JSONB)** - Handles staff insert/update
3. **get_notices(user_id INTEGER)** - Returns notices for a user
4. **get_dashboard_data(user_id INTEGER)** - Returns dashboard statistics

---

## SQL Files to Create

1. **tables.sql** - CREATE TABLE statements for all 17 tables
2. **seed-db.sql** - INSERT statements for:
   - Lookup tables (roles, statuses, etc.)
   - Initial admin user
   - Initial permissions
   - Sample data (optional)
3. **functions.sql** - Stored procedures/functions

---

## Next Steps

See `DATABASE_SCHEMA_PLAN.md` for detailed column definitions and SQL creation plan.
