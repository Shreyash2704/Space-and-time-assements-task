-- =====================================================
-- School Management System - Stored Procedures/Functions
-- =====================================================
-- This file contains PostgreSQL stored procedures and
-- functions used by the School Management System.
-- 
-- Usage: psql -d school_mgmt -f functions.sql
-- 
-- Note: Run tables.sql first before running this file
-- =====================================================

-- =====================================================
-- 1. STUDENT_ADD_UPDATE FUNCTION
-- =====================================================
-- Handles both INSERT and UPDATE operations for students
-- Input: JSONB payload with student data
-- Returns: JSONB with status, message, and userId

CREATE OR REPLACE FUNCTION student_add_update(payload JSONB)
RETURNS JSONB AS $$
DECLARE
    v_user_id INTEGER;
    v_role_id INTEGER;
    v_student_role_id INTEGER := 3; -- Student role ID
    v_user_exists BOOLEAN := false;
    v_result JSONB;
    v_name VARCHAR(255);
    v_email VARCHAR(255);
    v_phone VARCHAR(20);
    v_gender VARCHAR(20);
    v_dob DATE;
    v_class_name VARCHAR(100);
    v_section_name VARCHAR(50);
    v_roll INTEGER;
    v_admission_dt DATE;
    v_current_address TEXT;
    v_permanent_address TEXT;
    v_father_name VARCHAR(255);
    v_father_phone VARCHAR(20);
    v_mother_name VARCHAR(255);
    v_mother_phone VARCHAR(20);
    v_guardian_name VARCHAR(255);
    v_guardian_phone VARCHAR(20);
    v_relation_of_guardian VARCHAR(100);
    v_is_active BOOLEAN;
    v_reporter_id INTEGER;
BEGIN
    -- Extract values from JSONB payload
    v_user_id := (payload->>'id')::INTEGER;
    v_name := payload->>'name';
    v_email := payload->>'email';
    v_phone := payload->>'phone';
    v_gender := payload->>'gender';
    v_dob := (payload->>'dob')::DATE;
    v_class_name := payload->>'class';
    v_section_name := payload->>'section';
    v_roll := (payload->>'roll')::INTEGER;
    v_admission_dt := (payload->>'admissionDate')::DATE;
    v_current_address := payload->>'currentAddress';
    v_permanent_address := payload->>'permanentAddress';
    v_father_name := payload->>'fatherName';
    v_father_phone := payload->>'fatherPhone';
    v_mother_name := payload->>'motherName';
    v_mother_phone := payload->>'motherPhone';
    v_guardian_name := payload->>'guardianName';
    v_guardian_phone := payload->>'guardianPhone';
    v_relation_of_guardian := payload->>'relationOfGuardian';
    v_is_active := COALESCE((payload->>'systemAccess')::BOOLEAN, false);
    v_reporter_id := (payload->>'reporterId')::INTEGER;

    -- Check if user exists (for update)
    IF v_user_id IS NOT NULL THEN
        SELECT EXISTS(SELECT 1 FROM users WHERE id = v_user_id) INTO v_user_exists;
    END IF;

    -- Check if email already exists (for new user or email change)
    IF v_user_id IS NULL OR EXISTS(SELECT 1 FROM users WHERE email = v_email AND id != COALESCE(v_user_id, 0)) THEN
        IF EXISTS(SELECT 1 FROM users WHERE email = v_email) THEN
            RETURN jsonb_build_object(
                'status', false,
                'message', 'Email already exists',
                'userId', NULL
            );
        END IF;
    END IF;

    -- Get student role ID if not already set
    SELECT id INTO v_role_id FROM roles WHERE id = v_student_role_id;
    IF v_role_id IS NULL THEN
        RETURN jsonb_build_object(
            'status', false,
            'message', 'Student role not found',
            'userId', NULL
        );
    END IF;

    -- INSERT or UPDATE user
    IF v_user_exists THEN
        -- UPDATE existing user
        UPDATE users
        SET
            name = v_name,
            email = v_email,
            is_active = v_is_active,
            reporter_id = v_reporter_id,
            updated_at = CURRENT_TIMESTAMP,
            updated_dt = CURRENT_TIMESTAMP
        WHERE id = v_user_id;

        -- UPDATE or INSERT user profile
        INSERT INTO user_profiles (
            user_id, phone, gender, dob, class_name, section_name, roll,
            admission_dt, current_address, permanent_address,
            father_name, father_phone, mother_name, mother_phone,
            guardian_name, guardian_phone, relation_of_guardian,
            updated_at
        )
        VALUES (
            v_user_id, v_phone, v_gender, v_dob, v_class_name, v_section_name, v_roll,
            v_admission_dt, v_current_address, v_permanent_address,
            v_father_name, v_father_phone, v_mother_name, v_mother_phone,
            v_guardian_name, v_guardian_phone, v_relation_of_guardian,
            CURRENT_TIMESTAMP
        )
        ON CONFLICT (user_id) DO UPDATE
        SET
            phone = EXCLUDED.phone,
            gender = EXCLUDED.gender,
            dob = EXCLUDED.dob,
            class_name = EXCLUDED.class_name,
            section_name = EXCLUDED.section_name,
            roll = EXCLUDED.roll,
            admission_dt = EXCLUDED.admission_dt,
            current_address = EXCLUDED.current_address,
            permanent_address = EXCLUDED.permanent_address,
            father_name = EXCLUDED.father_name,
            father_phone = EXCLUDED.father_phone,
            mother_name = EXCLUDED.mother_name,
            mother_phone = EXCLUDED.mother_phone,
            guardian_name = EXCLUDED.guardian_name,
            guardian_phone = EXCLUDED.guardian_phone,
            relation_of_guardian = EXCLUDED.relation_of_guardian,
            updated_at = CURRENT_TIMESTAMP;

        RETURN jsonb_build_object(
            'status', true,
            'message', 'Student updated successfully',
            'userId', v_user_id
        );
    ELSE
        -- INSERT new user
        -- Note: Password should be set via password setup flow
        INSERT INTO users (
            name, email, password, role_id, is_active, is_email_verified,
            reporter_id, created_at, updated_at
        )
        VALUES (
            v_name, v_email, '', v_role_id, v_is_active, false,
            v_reporter_id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
        )
        RETURNING id INTO v_user_id;

        -- INSERT user profile
        INSERT INTO user_profiles (
            user_id, phone, gender, dob, class_name, section_name, roll,
            admission_dt, current_address, permanent_address,
            father_name, father_phone, mother_name, mother_phone,
            guardian_name, guardian_phone, relation_of_guardian,
            created_at, updated_at
        )
        VALUES (
            v_user_id, v_phone, v_gender, v_dob, v_class_name, v_section_name, v_roll,
            v_admission_dt, v_current_address, v_permanent_address,
            v_father_name, v_father_phone, v_mother_name, v_mother_phone,
            v_guardian_name, v_guardian_phone, v_relation_of_guardian,
            CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
        );

        RETURN jsonb_build_object(
            'status', true,
            'message', 'Student added successfully',
            'userId', v_user_id
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RETURN jsonb_build_object(
            'status', false,
            'message', 'Error: ' || SQLERRM,
            'userId', NULL
        );
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- 2. STAFF_ADD_UPDATE FUNCTION
-- =====================================================
-- Handles both INSERT and UPDATE operations for staff
-- Input: JSONB payload with staff data
-- Returns: JSONB with status, message, and userId

CREATE OR REPLACE FUNCTION staff_add_update(payload JSONB)
RETURNS JSONB AS $$
DECLARE
    v_user_id INTEGER;
    v_role_id INTEGER;
    v_user_exists BOOLEAN := false;
    v_result JSONB;
    v_name VARCHAR(255);
    v_email VARCHAR(255);
    v_phone VARCHAR(20);
    v_gender VARCHAR(20);
    v_dob DATE;
    v_join_dt DATE;
    v_marital_status VARCHAR(20);
    v_qualification TEXT;
    v_experience TEXT;
    v_current_address TEXT;
    v_permanent_address TEXT;
    v_father_name VARCHAR(255);
    v_mother_name VARCHAR(255);
    v_emergency_phone VARCHAR(20);
    v_is_active BOOLEAN;
    v_reporter_id INTEGER;
BEGIN
    -- Extract values from JSONB payload
    v_user_id := (payload->>'userId')::INTEGER;
    IF v_user_id IS NULL THEN
        v_user_id := (payload->>'id')::INTEGER;
    END IF;
    v_name := payload->>'name';
    v_email := payload->>'email';
    v_phone := payload->>'phone';
    v_gender := payload->>'gender';
    v_dob := (payload->>'dob')::DATE;
    v_join_dt := (payload->>'joinDate')::DATE;
    v_marital_status := payload->>'maritalStatus';
    v_qualification := payload->>'qualification';
    v_experience := payload->>'experience';
    v_current_address := payload->>'currentAddress';
    v_permanent_address := payload->>'permanentAddress';
    v_father_name := payload->>'fatherName';
    v_mother_name := payload->>'motherName';
    v_emergency_phone := payload->>'emergencyPhone';
    v_is_active := COALESCE((payload->>'systemAccess')::BOOLEAN, false);
    v_reporter_id := (payload->>'reporterId')::INTEGER;
    v_role_id := (payload->>'role')::INTEGER;

    -- Validate role_id
    IF v_role_id IS NULL OR v_role_id = 3 THEN
        RETURN jsonb_build_object(
            'status', false,
            'message', 'Invalid role. Staff cannot have student role.',
            'userId', NULL
        );
    END IF;

    -- Check if role exists
    IF NOT EXISTS(SELECT 1 FROM roles WHERE id = v_role_id) THEN
        RETURN jsonb_build_object(
            'status', false,
            'message', 'Role not found',
            'userId', NULL
        );
    END IF;

    -- Check if user exists (for update)
    IF v_user_id IS NOT NULL THEN
        SELECT EXISTS(SELECT 1 FROM users WHERE id = v_user_id) INTO v_user_exists;
    END IF;

    -- Check if email already exists (for new user or email change)
    IF v_user_id IS NULL OR EXISTS(SELECT 1 FROM users WHERE email = v_email AND id != COALESCE(v_user_id, 0)) THEN
        IF EXISTS(SELECT 1 FROM users WHERE email = v_email) THEN
            RETURN jsonb_build_object(
                'status', false,
                'message', 'Email already exists',
                'userId', NULL
            );
        END IF;
    END IF;

    -- INSERT or UPDATE user
    IF v_user_exists THEN
        -- UPDATE existing user
        UPDATE users
        SET
            name = v_name,
            email = v_email,
            role_id = v_role_id,
            is_active = v_is_active,
            reporter_id = v_reporter_id,
            updated_at = CURRENT_TIMESTAMP,
            updated_dt = CURRENT_TIMESTAMP
        WHERE id = v_user_id;

        -- UPDATE or INSERT user profile
        INSERT INTO user_profiles (
            user_id, phone, gender, dob, join_dt, marital_status,
            qualification, experience, current_address, permanent_address,
            father_name, mother_name, emergency_phone,
            updated_at
        )
        VALUES (
            v_user_id, v_phone, v_gender, v_dob, v_join_dt, v_marital_status,
            v_qualification, v_experience, v_current_address, v_permanent_address,
            v_father_name, v_mother_name, v_emergency_phone,
            CURRENT_TIMESTAMP
        )
        ON CONFLICT (user_id) DO UPDATE
        SET
            phone = EXCLUDED.phone,
            gender = EXCLUDED.gender,
            dob = EXCLUDED.dob,
            join_dt = EXCLUDED.join_dt,
            marital_status = EXCLUDED.marital_status,
            qualification = EXCLUDED.qualification,
            experience = EXCLUDED.experience,
            current_address = EXCLUDED.current_address,
            permanent_address = EXCLUDED.permanent_address,
            father_name = EXCLUDED.father_name,
            mother_name = EXCLUDED.mother_name,
            emergency_phone = EXCLUDED.emergency_phone,
            updated_at = CURRENT_TIMESTAMP;

        RETURN jsonb_build_object(
            'status', true,
            'message', 'Staff updated successfully',
            'userId', v_user_id
        );
    ELSE
        -- INSERT new user
        -- Note: Password should be set via password setup flow
        INSERT INTO users (
            name, email, password, role_id, is_active, is_email_verified,
            reporter_id, created_at, updated_at
        )
        VALUES (
            v_name, v_email, '', v_role_id, v_is_active, false,
            v_reporter_id, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
        )
        RETURNING id INTO v_user_id;

        -- INSERT user profile
        INSERT INTO user_profiles (
            user_id, phone, gender, dob, join_dt, marital_status,
            qualification, experience, current_address, permanent_address,
            father_name, mother_name, emergency_phone,
            created_at, updated_at
        )
        VALUES (
            v_user_id, v_phone, v_gender, v_dob, v_join_dt, v_marital_status,
            v_qualification, v_experience, v_current_address, v_permanent_address,
            v_father_name, v_mother_name, v_emergency_phone,
            CURRENT_TIMESTAMP, CURRENT_TIMESTAMP
        );

        RETURN jsonb_build_object(
            'status', true,
            'message', 'Staff added successfully',
            'userId', v_user_id
        );
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RETURN jsonb_build_object(
            'status', false,
            'message', 'Error: ' || SQLERRM,
            'userId', NULL
        );
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- 3. GET_NOTICES FUNCTION
-- =====================================================
-- Retrieves notices for a specific user based on their role
-- Input: user_id INTEGER
-- Returns: JSONB array of notices

CREATE OR REPLACE FUNCTION get_notices(p_user_id INTEGER)
RETURNS JSONB AS $$
DECLARE
    v_user_role_id INTEGER;
    v_user_role_name VARCHAR(100);
    v_notices JSONB;
BEGIN
    -- Get user's role
    SELECT u.role_id, LOWER(r.name) INTO v_user_role_id, v_user_role_name
    FROM users u
    JOIN roles r ON u.role_id = r.id
    WHERE u.id = p_user_id;

    IF v_user_role_id IS NULL THEN
        RETURN '[]'::JSONB;
    END IF;

    -- Build notices query based on user role
    -- Admin sees all published notices
    -- Other roles see notices where:
    --   1. recipient_type = 'all'
    --   2. recipient_type = 'role' AND recipient_role_id matches user's role
    --   3. recipient_type = 'specific' AND user is in the specific list
    -- Only published notices (status = 3) are shown

    SELECT jsonb_agg(
        jsonb_build_object(
            'id', n.id,
            'title', n.title,
            'description', n.description,
            'status', ns.alias,
            'statusId', n.status,
            'authorId', n.author_id,
            'author', u_author.name,
            'createdDate', n.created_dt,
            'updatedDate', n.updated_dt,
            'reviewedDate', n.reviewed_dt,
            'reviewerName', u_reviewer.name
        ) ORDER BY n.created_dt DESC
    ) INTO v_notices
    FROM notices n
    LEFT JOIN users u_author ON n.author_id = u_author.id
    LEFT JOIN users u_reviewer ON n.reviewer_id = u_reviewer.id
    LEFT JOIN notice_status ns ON n.status = ns.id
    WHERE (
        -- Published notices (status = 3) - shown based on recipient criteria
        (n.status = 3 AND (
            -- Admin sees all published notices
            v_user_role_id = 1
            OR
            -- Notices for all users (both 'all' and 'EV' mean everyone)
            (n.recipient_type = 'all' OR n.recipient_type = 'EV')
            OR
            -- Notices for specific role
            (n.recipient_type = 'role' AND n.recipient_role_id = v_user_role_id)
            OR
            -- Specific recipients (both 'specific' and 'SP' mean specific)
            ((n.recipient_type = 'specific' OR n.recipient_type = 'SP') AND (
                -- If recipient_role_id matches user's role, show the notice
                n.recipient_role_id = v_user_role_id
                -- Additional specific recipient logic could be added here based on recipient_first_field
            ))
        ))
        OR
        -- Draft notices (status = 1) - shown to the author
        (n.status = 1 AND n.author_id = p_user_id)
        OR
        -- Pending/Submitted notices (status = 2) - shown to the author and admins
        (n.status = 2 AND (n.author_id = p_user_id OR v_user_role_id = 1))
    );

    RETURN COALESCE(v_notices, '[]'::JSONB);
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- 4. GET_DASHBOARD_DATA FUNCTION
-- =====================================================
-- Aggregates dashboard statistics for a user
-- Input: user_id INTEGER
-- Returns: JSONB object with dashboard data

CREATE OR REPLACE FUNCTION get_dashboard_data(p_user_id INTEGER)
RETURNS JSONB AS $$
DECLARE
    v_user_role_id INTEGER;
    v_current_year INTEGER := EXTRACT(YEAR FROM CURRENT_DATE);
    v_prev_year INTEGER := v_current_year - 1;
    v_dashboard_data JSONB;
    v_students JSONB;
    v_teachers JSONB;
    v_parents JSONB;
    v_notices JSONB;
    v_leave_policies JSONB;
    v_celebrations JSONB;
    v_one_month_leave JSONB;
BEGIN
    -- Get user's role
    SELECT role_id INTO v_user_role_id
    FROM users
    WHERE id = p_user_id;

    IF v_user_role_id IS NULL THEN
        RETURN NULL;
    END IF;

    -- Students statistics
    SELECT jsonb_build_object(
        'heading', 'Students',
        'totalNumberCurrentYear', (
            SELECT COUNT(*)
            FROM users u
            JOIN user_profiles up ON u.id = up.user_id
            WHERE u.role_id = 3
            AND EXTRACT(YEAR FROM u.created_at) = v_current_year
        ),
        'totalNumberPercInComparisonFromPrevYear', (
            CASE
                WHEN (
                    SELECT COUNT(*)
                    FROM users u
                    WHERE u.role_id = 3
                    AND EXTRACT(YEAR FROM u.created_at) = v_prev_year
                ) > 0 THEN
                    ROUND(
                        (
                            (SELECT COUNT(*) FROM users u WHERE u.role_id = 3 AND EXTRACT(YEAR FROM u.created_at) = v_current_year)::NUMERIC -
                            (SELECT COUNT(*) FROM users u WHERE u.role_id = 3 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)::NUMERIC
                        ) /
                        (SELECT COUNT(*) FROM users u WHERE u.role_id = 3 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)::NUMERIC * 100,
                        2
                    )
                ELSE 0
            END
        ),
        'totalNumberValueInComparisonFromPrevYear', (
            (SELECT COUNT(*) FROM users u WHERE u.role_id = 3 AND EXTRACT(YEAR FROM u.created_at) = v_current_year) -
            (SELECT COUNT(*) FROM users u WHERE u.role_id = 3 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)
        )
    ) INTO v_students;

    -- Teachers statistics
    SELECT jsonb_build_object(
        'heading', 'Teachers',
        'totalNumberCurrentYear', (
            SELECT COUNT(*)
            FROM users u
            WHERE u.role_id = 2
            AND EXTRACT(YEAR FROM u.created_at) = v_current_year
        ),
        'totalNumberPercInComparisonFromPrevYear', (
            CASE
                WHEN (
                    SELECT COUNT(*)
                    FROM users u
                    WHERE u.role_id = 2
                    AND EXTRACT(YEAR FROM u.created_at) = v_prev_year
                ) > 0 THEN
                    ROUND(
                        (
                            (SELECT COUNT(*) FROM users u WHERE u.role_id = 2 AND EXTRACT(YEAR FROM u.created_at) = v_current_year)::NUMERIC -
                            (SELECT COUNT(*) FROM users u WHERE u.role_id = 2 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)::NUMERIC
                        ) /
                        (SELECT COUNT(*) FROM users u WHERE u.role_id = 2 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)::NUMERIC * 100,
                        2
                    )
                ELSE 0
            END
        ),
        'totalNumberValueInComparisonFromPrevYear', (
            (SELECT COUNT(*) FROM users u WHERE u.role_id = 2 AND EXTRACT(YEAR FROM u.created_at) = v_current_year) -
            (SELECT COUNT(*) FROM users u WHERE u.role_id = 2 AND EXTRACT(YEAR FROM u.created_at) = v_prev_year)
        )
    ) INTO v_teachers;

    -- Parents statistics (approximation - could be based on student count)
    SELECT jsonb_build_object(
        'heading', 'Parents',
        'totalNumberCurrentYear', (
            SELECT COUNT(DISTINCT up.father_name) + COUNT(DISTINCT up.mother_name)
            FROM users u
            JOIN user_profiles up ON u.id = up.user_id
            WHERE u.role_id = 3
            AND EXTRACT(YEAR FROM u.created_at) = v_current_year
        ),
        'totalNumberPercInComparisonFromPrevYear', 0,
        'totalNumberValueInComparisonFromPrevYear', 0
    ) INTO v_parents;

    -- Recent notices (using get_notices function)
    SELECT get_notices(p_user_id) INTO v_notices;

    -- Leave policies for the user
    SELECT jsonb_agg(
        jsonb_build_object(
            'id', lp.id,
            'name', lp.name,
            'totalDaysUsed', COALESCE(
                (SELECT SUM((ul.to_dt - ul.from_dt + 1))
                FROM user_leaves ul
                WHERE ul.user_id = p_user_id
                AND ul.leave_policy_id = lp.id
                AND ul.status = 2), -- Approved status
                0
            )
        )
    ) INTO v_leave_policies
    FROM user_leave_policy ulp
    JOIN leave_policies lp ON ulp.leave_policy_id = lp.id
    WHERE ulp.user_id = p_user_id
    AND lp.is_active = true;

    -- Celebrations (birthdays and anniversaries in current month)
    SELECT jsonb_agg(
        jsonb_build_object(
            'userId', u.id,
            'user', u.name,
            'event', CASE
                WHEN EXTRACT(MONTH FROM up.dob) = EXTRACT(MONTH FROM CURRENT_DATE) 
                     AND EXTRACT(DAY FROM up.dob) = EXTRACT(DAY FROM CURRENT_DATE) THEN 'Birthday'
                WHEN EXTRACT(MONTH FROM up.join_dt) = EXTRACT(MONTH FROM CURRENT_DATE) 
                     AND EXTRACT(DAY FROM up.join_dt) = EXTRACT(DAY FROM CURRENT_DATE) THEN 'Anniversary'
                ELSE NULL
            END,
            'eventDate', CASE
                WHEN EXTRACT(MONTH FROM up.dob) = EXTRACT(MONTH FROM CURRENT_DATE) 
                     AND EXTRACT(DAY FROM up.dob) = EXTRACT(DAY FROM CURRENT_DATE) THEN up.dob::TEXT
                WHEN EXTRACT(MONTH FROM up.join_dt) = EXTRACT(MONTH FROM CURRENT_DATE) 
                     AND EXTRACT(DAY FROM up.join_dt) = EXTRACT(DAY FROM CURRENT_DATE) THEN up.join_dt::TEXT
                ELSE NULL
            END
        )
    ) INTO v_celebrations
    FROM users u
    LEFT JOIN user_profiles up ON u.id = up.user_id
    WHERE u.is_active = true
    AND (
        (EXTRACT(MONTH FROM up.dob) = EXTRACT(MONTH FROM CURRENT_DATE) 
         AND EXTRACT(DAY FROM up.dob) = EXTRACT(DAY FROM CURRENT_DATE))
        OR
        (EXTRACT(MONTH FROM up.join_dt) = EXTRACT(MONTH FROM CURRENT_DATE) 
         AND EXTRACT(DAY FROM up.join_dt) = EXTRACT(DAY FROM CURRENT_DATE))
    );

    -- One month leave (upcoming leaves in next 30 days)
    SELECT jsonb_agg(
        jsonb_build_object(
            'userId', ul.user_id,
            'user', u.name,
            'fromDate', ul.from_dt::TEXT,
            'toDate', ul.to_dt::TEXT,
            'leaveType', lp.name
        )
    ) INTO v_one_month_leave
    FROM user_leaves ul
    JOIN users u ON ul.user_id = u.id
    JOIN leave_policies lp ON ul.leave_policy_id = lp.id
    WHERE ul.status = 2 -- Approved
    AND ul.from_dt BETWEEN CURRENT_DATE AND (CURRENT_DATE + INTERVAL '30 days')
    ORDER BY ul.from_dt;

    -- Build final dashboard data
    SELECT jsonb_build_object(
        'students', COALESCE(v_students, '{}'::JSONB),
        'teachers', COALESCE(v_teachers, '{}'::JSONB),
        'parents', COALESCE(v_parents, '{}'::JSONB),
        'notices', COALESCE(v_notices, '[]'::JSONB),
        'leavePolicies', COALESCE(v_leave_policies, '[]'::JSONB),
        'celebrations', COALESCE(v_celebrations, '[]'::JSONB),
        'oneMonthLeave', COALESCE(v_one_month_leave, '[]'::JSONB)
    ) INTO v_dashboard_data;

    RETURN v_dashboard_data;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- COMMENTS FOR DOCUMENTATION
-- =====================================================

COMMENT ON FUNCTION student_add_update(JSONB) IS 'Handles INSERT and UPDATE operations for students. Returns JSONB with status, message, and userId.';
COMMENT ON FUNCTION staff_add_update(JSONB) IS 'Handles INSERT and UPDATE operations for staff. Returns JSONB with status, message, and userId.';
COMMENT ON FUNCTION get_notices(INTEGER) IS 'Retrieves notices for a user based on their role. Returns JSONB array of notices. Input parameter: p_user_id.';
COMMENT ON FUNCTION get_dashboard_data(INTEGER) IS 'Aggregates dashboard statistics for a user. Returns JSONB object with students, teachers, parents, notices, leave policies, celebrations, and upcoming leaves. Input parameter: p_user_id.';

-- =====================================================
-- END OF FUNCTIONS
-- =====================================================
