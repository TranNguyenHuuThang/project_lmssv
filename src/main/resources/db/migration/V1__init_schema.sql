-- =====================================================================
-- 1. NHÓM AUTH & USER (Phân quyền RBAC, Chương trình khung, Tài khoản, Token)
-- =====================================================================
CREATE TABLE roles (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,             -- ADMIN, LECTURER, STUDENT
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE permissions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,            -- VD: COURSE_VIEW, DEBT_MANAGE
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE role_permissions (
    role_id BIGINT NOT NULL,
    permission_id BIGINT NOT NULL,
    PRIMARY KEY (role_id, permission_id),
    CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE curriculum_frameworks (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    major_name VARCHAR(150) NOT NULL,             -- VD: Công nghệ thông tin
    cohort_year INT NOT NULL,                     -- VD: 2024
    total_credits INT NOT NULL DEFAULT 150,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_curriculum_major_cohort (major_name, cohort_year),
    CONSTRAINT chk_curriculum_credits CHECK (total_credits > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(50) UNIQUE,                      -- MSSV / Mã GV / Mã Admin
    email VARCHAR(150) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,               -- Lưu BCrypt hash
    full_name VARCHAR(150) NOT NULL,
    phone VARCHAR(20),
    avatar_url VARCHAR(500),
    role_id BIGINT NOT NULL,
    curriculum_id BIGINT NULL,                    -- Gắn chương trình khung cho sinh viên
    email_verified BOOLEAN NOT NULL DEFAULT FALSE,
    status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, LOCKED, INACTIVE
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES roles(id),
    CONSTRAINT fk_users_curriculum FOREIGN KEY (curriculum_id) REFERENCES curriculum_frameworks(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lưu SHA-256 hash của refresh token (CHAR(64)) thay vì token thô để bảo mật và tránh quá độ dài
CREATE TABLE refresh_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    token_hash CHAR(64) NOT NULL UNIQUE,
    expires_at TIMESTAMP NOT NULL,
    revoked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_rt_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE verification_tokens (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    token_hash CHAR(64) NOT NULL UNIQUE,
    type VARCHAR(50) NOT NULL,                    -- RESET_PASSWORD, EMAIL_VERIFY
    expires_at TIMESTAMP NOT NULL,
    used BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_vt_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 2. NHÓM COURSE (Học kỳ, Học phần, Môn tiên quyết, Lớp học phần, Lịch dạy, Nội dung)
-- =====================================================================
CREATE TABLE semesters (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    code VARCHAR(30) NOT NULL UNIQUE,             -- VD: 2026_HK1
    name VARCHAR(100) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_semester_dates CHECK (end_date >= start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE courses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    course_code VARCHAR(30) NOT NULL UNIQUE,      -- VD: IT101
    title VARCHAR(200) NOT NULL,
    description TEXT,
    credits INT NOT NULL DEFAULT 3,
    tuition_fee DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_course_credits_fee CHECK (credits > 0 AND tuition_fee >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Môn tiên quyết (lưu ý: kiểm tra course_id != prerequisite_course_id ở tầng Service
-- vì MySQL 8 không cho CHECK trực tiếp trên cột có FK referential action)
CREATE TABLE course_prerequisites (
    course_id BIGINT NOT NULL,
    prerequisite_course_id BIGINT NOT NULL,
    PRIMARY KEY (course_id, prerequisite_course_id),
    CONSTRAINT fk_cp_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    CONSTRAINT fk_cp_prereq FOREIGN KEY (prerequisite_course_id) REFERENCES courses(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE curriculum_courses (
    curriculum_id BIGINT NOT NULL,
    course_id BIGINT NOT NULL,
    semester_order INT NOT NULL,                  -- Học kỳ dự kiến (1..8)
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (curriculum_id, course_id),
    CONSTRAINT fk_cc_curriculum FOREIGN KEY (curriculum_id) REFERENCES curriculum_frameworks(id) ON DELETE CASCADE,
    CONSTRAINT fk_cc_course FOREIGN KEY (course_id) REFERENCES courses(id) ON DELETE CASCADE,
    CONSTRAINT chk_cc_semester_order CHECK (semester_order >= 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE class_sections (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    section_code VARCHAR(50) NOT NULL UNIQUE,     -- VD: IT102_01
    course_id BIGINT NOT NULL,
    semester_id BIGINT NOT NULL,
    lecturer_id BIGINT NOT NULL,
    max_students INT NOT NULL DEFAULT 50,
    status VARCHAR(30) NOT NULL DEFAULT 'OPEN',   -- OPEN, CLOSED, FINISHED
    version BIGINT NOT NULL DEFAULT 0,            -- Optimistic locking (@Version) chống đăng ký vượt sĩ số
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_cs_course FOREIGN KEY (course_id) REFERENCES courses(id),
    CONSTRAINT fk_cs_semester FOREIGN KEY (semester_id) REFERENCES semesters(id),
    CONSTRAINT fk_cs_lecturer FOREIGN KEY (lecturer_id) REFERENCES users(id),
    CONSTRAINT chk_cs_max_students CHECK (max_students > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE class_schedules (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    class_section_id BIGINT NOT NULL,
    day_of_week TINYINT NOT NULL,                 -- 2 (Thứ 2) .. 8 (Chủ nhật)
    start_period TINYINT NOT NULL,                -- Tiết bắt đầu (1..15)
    end_period TINYINT NOT NULL,                  -- Tiết kết thúc
    room VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_sch_section FOREIGN KEY (class_section_id) REFERENCES class_sections(id) ON DELETE CASCADE,
    CONSTRAINT chk_schedule_dow CHECK (day_of_week BETWEEN 2 AND 8),
    CONSTRAINT chk_schedule_period CHECK (start_period >= 1 AND end_period >= start_period)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE course_sections (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    class_section_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,                  -- VD: Chương 1: Tổng quan...
    sort_order INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_csec_class FOREIGN KEY (class_section_id) REFERENCES class_sections(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE lessons (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    course_section_id BIGINT NOT NULL,
    title VARCHAR(200) NOT NULL,
    content_type VARCHAR(30) NOT NULL,            -- VIDEO, PDF, SLIDE, TEXT
    content_url VARCHAR(500),
    duration_seconds INT DEFAULT 0,
    sort_order INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_lesson_sec FOREIGN KEY (course_section_id) REFERENCES course_sections(id) ON DELETE CASCADE,
    CONSTRAINT chk_lesson_duration CHECK (duration_seconds >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 3. NHÓM ENROLLMENT (Đăng ký học phần, Tiến độ học, Kết quả đào tạo)
-- =====================================================================
CREATE TABLE enrollments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT NOT NULL,
    class_section_id BIGINT NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'ENROLLED', -- ENROLLED, DROPPED, COMPLETED
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_student_section (student_id, class_section_id),
    CONSTRAINT fk_enr_student FOREIGN KEY (student_id) REFERENCES users(id),
    CONSTRAINT fk_enr_section FOREIGN KEY (class_section_id) REFERENCES class_sections(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE lesson_progress (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL,
    lesson_id BIGINT NOT NULL,
    is_completed BOOLEAN NOT NULL DEFAULT FALSE,
    completed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_enr_lesson (enrollment_id, lesson_id),
    CONSTRAINT fk_lp_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT fk_lp_lesson FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE grades (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id BIGINT NOT NULL UNIQUE,
    attendance_score DECIMAL(4, 2) DEFAULT NULL,
    midterm_score DECIMAL(4, 2) DEFAULT NULL,
    final_score DECIMAL(4, 2) DEFAULT NULL,
    total_score DECIMAL(4, 2) DEFAULT NULL,
    gpa_4 DECIMAL(3, 2) DEFAULT NULL,             -- Hệ 4 để đối chiếu xét học bổng
    letter_grade VARCHAR(5) DEFAULT NULL,         -- A, B+, B, C+, C, D+, D, F
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_grade_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE CASCADE,
    CONSTRAINT chk_grade_scores CHECK (
        (attendance_score IS NULL OR attendance_score BETWEEN 0 AND 10) AND
        (midterm_score IS NULL OR midterm_score BETWEEN 0 AND 10) AND
        (final_score IS NULL OR final_score BETWEEN 0 AND 10) AND
        (total_score IS NULL OR total_score BETWEEN 0 AND 10)
    ),
    CONSTRAINT chk_grade_gpa4 CHECK (gpa_4 IS NULL OR gpa_4 BETWEEN 0 AND 4)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 4. NHÓM ELIBRARY (Thư viện sách & giáo trình điện tử)
-- =====================================================================
CREATE TABLE ebooks (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    author VARCHAR(150),
    isbn VARCHAR(50) UNIQUE,
    category VARCHAR(100),
    description TEXT,
    price DECIMAL(15, 2) NOT NULL DEFAULT 0.00,   -- 0 = miễn phí
    cover_url VARCHAR(500),
    file_url VARCHAR(500) NOT NULL,
    preview_url VARCHAR(500),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_ebook_price CHECK (price >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ebook_access (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    ebook_id BIGINT NOT NULL,
    granted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_user_ebook (user_id, ebook_id),
    CONSTRAINT fk_ea_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT fk_ea_ebook FOREIGN KEY (ebook_id) REFERENCES ebooks(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 5. NHÓM PAYMENT (Công nợ, Chi tiết công nợ, Giao dịch, Học bổng)
-- =====================================================================
CREATE TABLE debts (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id BIGINT NOT NULL,
    semester_id BIGINT NULL,
    title VARCHAR(255) NOT NULL,                  -- VD: Học phí HK1 2026-2027
    amount DECIMAL(15, 2) NOT NULL,
    paid_amount DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    due_date DATE,
    status VARCHAR(30) NOT NULL DEFAULT 'UNPAID', -- UNPAID, PARTIAL, PAID, OVERDUE
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_debt_student FOREIGN KEY (student_id) REFERENCES users(id),
    CONSTRAINT fk_debt_semester FOREIGN KEY (semester_id) REFERENCES semesters(id),
    CONSTRAINT chk_debts_amount CHECK (amount >= 0 AND paid_amount >= 0 AND paid_amount <= amount)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chi tiết từng khoản phí trong công nợ (truy ngược về lớp học phần đã đăng ký)
CREATE TABLE debt_items (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    debt_id BIGINT NOT NULL,
    enrollment_id BIGINT NULL,
    description VARCHAR(255) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_debt_enrollment (debt_id, enrollment_id),
    CONSTRAINT fk_di_debt FOREIGN KEY (debt_id) REFERENCES debts(id) ON DELETE CASCADE,
    CONSTRAINT fk_di_enrollment FOREIGN KEY (enrollment_id) REFERENCES enrollments(id) ON DELETE SET NULL,
    CONSTRAINT chk_debt_item_amount CHECK (amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE payment_transactions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    transaction_code VARCHAR(100) NOT NULL UNIQUE,
    idempotency_key VARCHAR(100) NULL UNIQUE,     -- Chống tạo giao dịch trùng khi bấm 2 lần
    user_id BIGINT NOT NULL,
    payment_type VARCHAR(30) NOT NULL,            -- DEBT, EBOOK
    reference_id BIGINT NOT NULL,                 -- debt_id hoặc ebook_id
    amount DECIMAL(15, 2) NOT NULL,
    payment_method VARCHAR(50) NOT NULL,          -- BANK, VNPAY, MOMO
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING', -- PENDING, SUCCESS, FAILED
    gateway_response TEXT,
    paid_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_pt_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT chk_pt_amount CHECK (amount > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE scholarships (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    semester_id BIGINT NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    quota INT NOT NULL DEFAULT 10,
    min_gpa DECIMAL(3, 2) DEFAULT 3.20,
    deadline DATE NOT NULL,
    description TEXT,
    status VARCHAR(30) NOT NULL DEFAULT 'OPEN',   -- OPEN, CLOSED
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_schol_semester FOREIGN KEY (semester_id) REFERENCES semesters(id),
    CONSTRAINT chk_schol_values CHECK (
        amount >= 0 AND quota > 0 AND (min_gpa IS NULL OR min_gpa BETWEEN 0.00 AND 4.00)
    )
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE scholarship_applications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    scholarship_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    reason TEXT,
    attachment_url VARCHAR(500),
    status VARCHAR(30) NOT NULL DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED
    applied_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_schol_student (scholarship_id, student_id),
    CONSTRAINT fk_sa_schol FOREIGN KEY (scholarship_id) REFERENCES scholarships(id),
    CONSTRAINT fk_sa_student FOREIGN KEY (student_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 6. NHÓM NOTIFICATION, NEWS & SURVEY
-- =====================================================================
CREATE TABLE news (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    author_id BIGINT NOT NULL,
    target_role VARCHAR(30) DEFAULT 'ALL',        -- ALL, STUDENT, LECTURER
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_news_author FOREIGN KEY (author_id) REFERENCES users(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE notifications (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type VARCHAR(50) NOT NULL DEFAULT 'SYSTEM',   -- PAYMENT, ENROLLMENT, EBOOK, SYSTEM
    is_read BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_notif_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE surveys (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    target_role VARCHAR(30) NOT NULL DEFAULT 'ALL', -- ALL, STUDENT, LECTURER
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT chk_survey_dates CHECK (end_date >= start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE survey_questions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    question_text VARCHAR(500) NOT NULL,
    question_type VARCHAR(30) NOT NULL DEFAULT 'RATING', -- RATING, TEXT, SINGLE_CHOICE
    options_json JSON NULL,                              -- Danh sách lựa chọn khi type = SINGLE_CHOICE
    sort_order INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_sq_survey FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE survey_responses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    survey_id BIGINT NOT NULL,
    question_id BIGINT NOT NULL,
    user_id BIGINT NOT NULL,
    answer_text TEXT,
    rating_value TINYINT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_sr_question_user (question_id, user_id),
    CONSTRAINT fk_sr_survey FOREIGN KEY (survey_id) REFERENCES surveys(id) ON DELETE CASCADE,
    CONSTRAINT fk_sr_question FOREIGN KEY (question_id) REFERENCES survey_questions(id) ON DELETE CASCADE,
    CONSTRAINT fk_sr_user FOREIGN KEY (user_id) REFERENCES users(id),
    CONSTRAINT chk_sr_rating CHECK (rating_value IS NULL OR rating_value BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 7. NHÓM HẠ TẦNG KAFKA (Idempotency đa Consumer Group & Outbox Pattern)
-- =====================================================================
CREATE TABLE kafka_processed_events (
    event_id VARCHAR(100) NOT NULL,
    consumer_group VARCHAR(100) NOT NULL,
    topic VARCHAR(150) NOT NULL,
    processed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (event_id, consumer_group)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE outbox_events (
    id CHAR(36) PRIMARY KEY,                      -- UUID dùng luôn làm event_id gửi lên Kafka
    aggregate_type VARCHAR(100) NOT NULL,         -- VD: PAYMENT, ENROLLMENT
    aggregate_id VARCHAR(100) NOT NULL,
    event_type VARCHAR(100) NOT NULL,             -- VD: PaymentCompletedEvent
    topic VARCHAR(150) NOT NULL,
    payload JSON NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING', -- PENDING, PUBLISHED, FAILED
    retry_count INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    published_at TIMESTAMP NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================================
-- 8. INDEX TỐI ƯU TRUY VẤN
-- =====================================================================
CREATE INDEX idx_users_role ON users(role_id);
CREATE INDEX idx_users_curriculum ON users(curriculum_id);
CREATE INDEX idx_cs_semester_lecturer ON class_sections(semester_id, lecturer_id);
CREATE INDEX idx_csch_section ON class_schedules(class_section_id);
CREATE INDEX idx_enrollments_section ON enrollments(class_section_id);
CREATE INDEX idx_debts_student_status ON debts(student_id, status);
CREATE INDEX idx_pt_user_status ON payment_transactions(user_id, status);
CREATE INDEX idx_pt_type_ref ON payment_transactions(payment_type, reference_id);
CREATE INDEX idx_sa_student ON scholarship_applications(student_id);
CREATE INDEX idx_news_pub_role_created ON news(is_published, target_role, created_at);
CREATE INDEX idx_notif_user_read ON notifications(user_id, is_read);
CREATE INDEX idx_outbox_status_created ON outbox_events(status, created_at);