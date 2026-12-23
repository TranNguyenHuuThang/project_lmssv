-- =====================================================================
-- 1. ROLES & PERMISSIONS (RBAC đầy đủ, không hardcode ID)
-- =====================================================================
INSERT INTO roles (name, description) VALUES
    ('ADMIN', 'Quản trị viên hệ thống'),
    ('LECTURER', 'Giảng viên'),
    ('STUDENT', 'Sinh viên');

INSERT INTO permissions (name, description) VALUES
    ('USER_VIEW', 'Xem danh sách người dùng'),
    ('USER_MANAGE', 'Quản lý người dùng (thêm, sửa, khóa)'),
    ('ROLE_MANAGE', 'Quản lý vai trò và phân quyền'),
    ('CURRICULUM_VIEW', 'Xem chương trình khung'),
    ('COURSE_VIEW', 'Xem học phần và lịch học'),
    ('COURSE_MANAGE', 'Quản lý học phần và lớp học phần'),
    ('SCHEDULE_MANAGE', 'Quản lý lịch giảng dạy'),
    ('ENROLLMENT_CREATE', 'Đăng ký học phần'),
    ('ENROLLMENT_VIEW', 'Xem danh sách đăng ký và tiến độ'),
    ('LESSON_MANAGE', 'Quản lý chương và bài giảng'),
    ('GRADE_VIEW', 'Xem kết quả học tập'),
    ('GRADE_MANAGE', 'Nhập và cập nhật điểm số'),
    ('EBOOK_VIEW', 'Xem thư viện sách điện tử'),
    ('EBOOK_MANAGE', 'Quản lý sách điện tử'),
    ('EBOOK_BUY', 'Mua sách điện tử'),
    ('DEBT_VIEW', 'Tra cứu công nợ'),
    ('DEBT_MANAGE', 'Quản lý công nợ sinh viên'),
    ('PAYMENT_CREATE', 'Thực hiện thanh toán'),
    ('PAYMENT_VIEW', 'Xem lịch sử giao dịch'),
    ('SCHOLARSHIP_APPLY', 'Đăng ký xét học bổng'),
    ('SCHOLARSHIP_MANAGE', 'Quản lý và duyệt học bổng'),
    ('NEWS_VIEW', 'Xem tin tức và thông báo'),
    ('NEWS_MANAGE', 'Quản lý tin tức và thông báo'),
    ('SURVEY_SUBMIT', 'Thực hiện khảo sát'),
    ('SURVEY_MANAGE', 'Quản lý khảo sát và xem kết quả'),
    ('REPORT_VIEW', 'Xem thống kê báo cáo');

-- ADMIN có toàn bộ quyền
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
CROSS JOIN permissions p
WHERE r.name = 'ADMIN';

-- LECTURER
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.name IN (
    'CURRICULUM_VIEW', 'COURSE_VIEW', 'ENROLLMENT_VIEW', 'LESSON_MANAGE',
    'GRADE_VIEW', 'GRADE_MANAGE', 'EBOOK_VIEW', 'NEWS_VIEW',
    'SURVEY_SUBMIT', 'REPORT_VIEW'
)
WHERE r.name = 'LECTURER';

-- STUDENT
INSERT INTO role_permissions (role_id, permission_id)
SELECT r.id, p.id
FROM roles r
JOIN permissions p ON p.name IN (
    'CURRICULUM_VIEW', 'COURSE_VIEW', 'ENROLLMENT_CREATE', 'ENROLLMENT_VIEW',
    'GRADE_VIEW', 'EBOOK_VIEW', 'EBOOK_BUY', 'DEBT_VIEW',
    'PAYMENT_CREATE', 'PAYMENT_VIEW', 'SCHOLARSHIP_APPLY', 'NEWS_VIEW',
    'SURVEY_SUBMIT'
)
WHERE r.name = 'STUDENT';

-- =====================================================================
-- 2. CHƯƠNG TRÌNH KHUNG & USERS MẪU
-- LƯU Ý: Thay chuỗi password bên dưới bằng hash BCrypt thật trước khi test login!
-- =====================================================================
INSERT INTO curriculum_frameworks (major_name, cohort_year, total_credits, description) VALUES
    ('Công nghệ thông tin', 2024, 150, 'Chương trình đào tạo kỹ sư CNTT khóa 2024');

INSERT INTO users (code, email, password, full_name, phone, role_id, curriculum_id, email_verified, status) VALUES
    ('AD001', 'admin@lms.edu.vn', '$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_GENERATED_BY_SPRING_SEC00', 'Quản trị viên LMS', '0900000001',
        (SELECT id FROM roles WHERE name = 'ADMIN'), NULL, TRUE, 'ACTIVE'),
    ('GV001', 'giangvien@lms.edu.vn', '$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_GENERATED_BY_SPRING_SEC00', 'Nguyễn Văn Giảng', '0900000002',
        (SELECT id FROM roles WHERE name = 'LECTURER'), NULL, TRUE, 'ACTIVE'),
    ('SV001', 'sinhvien@lms.edu.vn', '$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_GENERATED_BY_SPRING_SEC00', 'Trần Minh Học', '0900000003',
        (SELECT id FROM roles WHERE name = 'STUDENT'),
        (SELECT id FROM curriculum_frameworks WHERE major_name = 'Công nghệ thông tin' AND cohort_year = 2024),
        TRUE, 'ACTIVE'),
    ('SV002', 'sinhvien2@lms.edu.vn', '$2a$10$REPLACE_WITH_REAL_BCRYPT_HASH_GENERATED_BY_SPRING_SEC00', 'Lê Thu Hà', '0900000004',
        (SELECT id FROM roles WHERE name = 'STUDENT'),
        (SELECT id FROM curriculum_frameworks WHERE major_name = 'Công nghệ thông tin' AND cohort_year = 2024),
        TRUE, 'ACTIVE');

-- =====================================================================
-- 3. HỌC KỲ, HỌC PHẦN, TIÊN QUYẾT, LỚP HỌC PHẦN, LỊCH DẠY, BÀI GIẢNG
-- =====================================================================
INSERT INTO semesters (code, name, start_date, end_date, is_active) VALUES
    ('2025_HK2', 'Học kỳ 2 năm học 2025-2026', '2026-02-01', '2026-06-15', FALSE),
    ('2026_HK1', 'Học kỳ 1 năm học 2026-2027', '2026-09-01', '2027-01-15', TRUE);

INSERT INTO courses (course_code, title, description, credits, tuition_fee) VALUES
    ('IT101', 'Nhập môn Lập trình', 'Tư duy thuật toán và lập trình cơ bản', 3, 1800000.00),
    ('IT102', 'Lập trình hướng đối tượng (Java)', 'Cơ bản và nâng cao về OOP trong Java', 3, 1800000.00),
    ('IT202', 'Cơ sở dữ liệu MySQL', 'Thiết kế CSDL quan hệ và tối ưu truy vấn', 3, 1800000.00);

INSERT INTO course_prerequisites (course_id, prerequisite_course_id)
SELECT c.id, p.id
FROM courses c
JOIN courses p ON p.course_code = 'IT101'
WHERE c.course_code = 'IT102';

INSERT INTO curriculum_courses (curriculum_id, course_id, semester_order, is_mandatory)
SELECT cf.id, c.id,
    CASE c.course_code WHEN 'IT101' THEN 1 WHEN 'IT102' THEN 2 WHEN 'IT202' THEN 3 END,
    TRUE
FROM curriculum_frameworks cf
JOIN courses c ON c.course_code IN ('IT101', 'IT102', 'IT202')
WHERE cf.major_name = 'Công nghệ thông tin' AND cf.cohort_year = 2024;

INSERT INTO class_sections (section_code, course_id, semester_id, lecturer_id, max_students, status) VALUES
    ('IT101_2025HK2_01',
        (SELECT id FROM courses WHERE course_code = 'IT101'),
        (SELECT id FROM semesters WHERE code = '2025_HK2'),
        (SELECT id FROM users WHERE code = 'GV001'), 50, 'FINISHED'),
    ('IT102_01',
        (SELECT id FROM courses WHERE course_code = 'IT102'),
        (SELECT id FROM semesters WHERE code = '2026_HK1'),
        (SELECT id FROM users WHERE code = 'GV001'), 50, 'OPEN'),
    ('IT202_01',
        (SELECT id FROM courses WHERE course_code = 'IT202'),
        (SELECT id FROM semesters WHERE code = '2026_HK1'),
        (SELECT id FROM users WHERE code = 'GV001'), 45, 'OPEN');

INSERT INTO class_schedules (class_section_id, day_of_week, start_period, end_period, room) VALUES
    ((SELECT id FROM class_sections WHERE section_code = 'IT101_2025HK2_01'), 3, 1, 3, 'A1.02'),
    ((SELECT id FROM class_sections WHERE section_code = 'IT102_01'), 2, 1, 3, 'A2.01'),
    ((SELECT id FROM class_sections WHERE section_code = 'IT202_01'), 4, 4, 6, 'B1.05');

INSERT INTO course_sections (class_section_id, title, sort_order) VALUES
    ((SELECT id FROM class_sections WHERE section_code = 'IT102_01'), 'Chương 1: Tổng quan về OOP & Java', 1),
    ((SELECT id FROM class_sections WHERE section_code = 'IT102_01'), 'Chương 2: Kế thừa và Đa hình', 2),
    ((SELECT id FROM class_sections WHERE section_code = 'IT202_01'), 'Chương 1: Thiết kế ERD & Chuẩn hóa', 1);

INSERT INTO lessons (course_section_id, title, content_type, content_url, duration_seconds, sort_order)
SELECT cs.id, 'Giới thiệu Class và Object', 'VIDEO', '/videos/oop-01.mp4', 1200, 1
FROM course_sections cs
JOIN class_sections cls ON cs.class_section_id = cls.id
WHERE cls.section_code = 'IT102_01' AND cs.sort_order = 1;

INSERT INTO lessons (course_section_id, title, content_type, content_url, duration_seconds, sort_order)
SELECT cs.id, 'Slide Encapsulation & Access Modifier', 'SLIDE', '/slides/oop-02.pdf', 0, 2
FROM course_sections cs
JOIN class_sections cls ON cs.class_section_id = cls.id
WHERE cls.section_code = 'IT102_01' AND cs.sort_order = 1;

INSERT INTO lessons (course_section_id, title, content_type, content_url, duration_seconds, sort_order)
SELECT cs.id, 'Tài liệu chuẩn hóa 1NF - 3NF', 'PDF', '/docs/db-norm.pdf', 0, 1
FROM course_sections cs
JOIN class_sections cls ON cs.class_section_id = cls.id
WHERE cls.section_code = 'IT202_01' AND cs.sort_order = 1;

-- =====================================================================
-- 4. ĐĂNG KÝ HỌC PHẦN, TIẾN ĐỘ HỌC & ĐIỂM SỐ
-- =====================================================================
INSERT INTO enrollments (student_id, class_section_id, status) VALUES
    ((SELECT id FROM users WHERE code = 'SV001'), (SELECT id FROM class_sections WHERE section_code = 'IT101_2025HK2_01'), 'COMPLETED'),
    ((SELECT id FROM users WHERE code = 'SV001'), (SELECT id FROM class_sections WHERE section_code = 'IT102_01'), 'ENROLLED'),
    ((SELECT id FROM users WHERE code = 'SV001'), (SELECT id FROM class_sections WHERE section_code = 'IT202_01'), 'ENROLLED'),
    ((SELECT id FROM users WHERE code = 'SV002'), (SELECT id FROM class_sections WHERE section_code = 'IT102_01'), 'ENROLLED');

INSERT INTO lesson_progress (enrollment_id, lesson_id, is_completed, completed_at)
SELECT e.id, l.id, TRUE, '2026-09-10 14:30:00'
FROM enrollments e
JOIN users u ON e.student_id = u.id
JOIN class_sections cls ON e.class_section_id = cls.id
JOIN course_sections cs ON cs.class_section_id = cls.id AND cs.sort_order = 1
JOIN lessons l ON l.course_section_id = cs.id AND l.sort_order = 1
WHERE u.code = 'SV001' AND cls.section_code = 'IT102_01';

-- Điểm đã hoàn tất cho SV001 (đủ GPA xét học bổng >= 3.20)
INSERT INTO grades (enrollment_id, attendance_score, midterm_score, final_score, total_score, gpa_4, letter_grade)
SELECT e.id, 10.00, 8.00, 8.50, 8.50, 4.00, 'A'
FROM enrollments e
JOIN users u ON e.student_id = u.id
JOIN class_sections cls ON e.class_section_id = cls.id
WHERE u.code = 'SV001' AND cls.section_code = 'IT101_2025HK2_01';

-- Điểm quá trình đang cập nhật cho SV001 ở học kỳ hiện tại
INSERT INTO grades (enrollment_id, attendance_score, midterm_score, final_score, total_score, gpa_4, letter_grade)
SELECT e.id, 9.00, 8.00, NULL, NULL, NULL, NULL
FROM enrollments e
JOIN users u ON e.student_id = u.id
JOIN class_sections cls ON e.class_section_id = cls.id
WHERE u.code = 'SV001' AND cls.section_code = 'IT102_01';

-- =====================================================================
-- 5. THƯ VIỆN SÁCH ĐIỆN TỬ
-- =====================================================================
INSERT INTO ebooks (title, author, isbn, category, description, price, file_url, preview_url) VALUES
    ('Giáo trình Java Spring Boot Thực Chiến', 'Nguyễn Văn A', '978-604-0001', 'Công nghệ thông tin',
        'Tài liệu hướng dẫn xây dựng backend Spring Boot & Kafka', 120000.00, '/ebooks/spring-boot.pdf', '/ebooks/spring-boot-preview.pdf'),
    ('Nhập môn Cơ sở dữ liệu', 'Trần Văn B', '978-604-0002', 'Cơ sở dữ liệu',
        'Giáo trình miễn phí cho sinh viên', 0.00, '/ebooks/db-intro.pdf', '/ebooks/db-intro.pdf');

-- Cấp sẵn quyền đọc sách miễn phí cho SV001 (để lại sách có phí phục vụ test luồng mua + Kafka)
INSERT INTO ebook_access (user_id, ebook_id)
SELECT u.id, eb.id
FROM users u
JOIN ebooks eb ON eb.isbn = '978-604-0002'
WHERE u.code = 'SV001';

-- =====================================================================
-- 6. CÔNG NỢ, CHI TIẾT CÔNG NỢ, GIAO DỊCH MẪU & HỌC BỔNG
-- =====================================================================
INSERT INTO debts (student_id, semester_id, title, amount, paid_amount, due_date, status) VALUES
    ((SELECT id FROM users WHERE code = 'SV001'), (SELECT id FROM semesters WHERE code = '2025_HK2'),
        'Học phí HK2 2025-2026', 1800000.00, 1800000.00, '2026-03-15', 'PAID'),
    ((SELECT id FROM users WHERE code = 'SV001'), (SELECT id FROM semesters WHERE code = '2026_HK1'),
        'Học phí HK1 2026-2027', 3600000.00, 0.00, '2027-01-15', 'UNPAID'),
    ((SELECT id FROM users WHERE code = 'SV002'), (SELECT id FROM semesters WHERE code = '2026_HK1'),
        'Học phí HK1 2026-2027', 1800000.00, 0.00, '2027-01-15', 'UNPAID');

INSERT INTO debt_items (debt_id, enrollment_id, description, amount)
SELECT d.id, e.id, 'Học phí lớp IT101_2025HK2_01', 1800000.00
FROM debts d
JOIN users u ON d.student_id = u.id
JOIN semesters s ON d.semester_id = s.id
JOIN enrollments e ON e.student_id = u.id
JOIN class_sections cs ON e.class_section_id = cs.id
WHERE u.code = 'SV001' AND s.code = '2025_HK2' AND cs.section_code = 'IT101_2025HK2_01';

INSERT INTO debt_items (debt_id, enrollment_id, description, amount)
SELECT d.id, e.id, 'Học phí lớp IT102_01', 1800000.00
FROM debts d
JOIN users u ON d.student_id = u.id
JOIN semesters s ON d.semester_id = s.id
JOIN enrollments e ON e.student_id = u.id
JOIN class_sections cs ON e.class_section_id = cs.id
WHERE u.code = 'SV001' AND s.code = '2026_HK1' AND cs.section_code = 'IT102_01';

INSERT INTO debt_items (debt_id, enrollment_id, description, amount)
SELECT d.id, e.id, 'Học phí lớp IT202_01', 1800000.00
FROM debts d
JOIN users u ON d.student_id = u.id
JOIN semesters s ON d.semester_id = s.id
JOIN enrollments e ON e.student_id = u.id
JOIN class_sections cs ON e.class_section_id = cs.id
WHERE u.code = 'SV001' AND s.code = '2026_HK1' AND cs.section_code = 'IT202_01';

INSERT INTO debt_items (debt_id, enrollment_id, description, amount)
SELECT d.id, e.id, 'Học phí lớp IT102_01', 1800000.00
FROM debts d
JOIN users u ON d.student_id = u.id
JOIN semesters s ON d.semester_id = s.id
JOIN enrollments e ON e.student_id = u.id
JOIN class_sections cs ON e.class_section_id = cs.id
WHERE u.code = 'SV002' AND s.code = '2026_HK1' AND cs.section_code = 'IT102_01';

INSERT INTO payment_transactions (transaction_code, idempotency_key, user_id, payment_type, reference_id, amount, payment_method, status, paid_at)
SELECT 'TXN_2026_0001', 'idem-seed-0001', u.id, 'DEBT', d.id, 1800000.00, 'VNPAY', 'SUCCESS', '2026-03-10 09:30:00'
FROM debts d
JOIN users u ON d.student_id = u.id
JOIN semesters s ON d.semester_id = s.id
WHERE u.code = 'SV001' AND s.code = '2025_HK2';

INSERT INTO scholarships (name, semester_id, amount, quota, min_gpa, deadline, description, status) VALUES
    ('Học bổng Khuyến khích học tập HK1 2026-2027',
        (SELECT id FROM semesters WHERE code = '2026_HK1'),
        5000000.00, 10, 3.20, '2027-01-10', 'Dành cho sinh viên có GPA hệ 4 từ 3.20 trở lên', 'OPEN');

INSERT INTO scholarship_applications (scholarship_id, student_id, reason, status)
SELECT sc.id, u.id, 'Đạt GPA 4.00 ở học kỳ 2 năm học 2025-2026', 'PENDING'
FROM scholarships sc
JOIN users u ON u.code = 'SV001'
WHERE sc.name = 'Học bổng Khuyến khích học tập HK1 2026-2027';

-- =====================================================================
-- 7. TIN TỨC, THÔNG BÁO & KHẢO SÁT
-- =====================================================================
INSERT INTO news (title, content, author_id, target_role, is_published) VALUES
    ('Thông báo khai giảng HK1 2026-2027',
        'Sinh viên xem lịch học và hoàn tất đóng học phí trước ngày 15/01/2027.',
        (SELECT id FROM users WHERE code = 'AD001'), 'ALL', TRUE),
    ('Mở đợt đăng ký học bổng HK1 2026-2027',
        'Sinh viên có GPA >= 3.20 nộp hồ sơ xét duyệt trực tuyến trước ngày 10/01/2027.',
        (SELECT id FROM users WHERE code = 'AD001'), 'STUDENT', TRUE);

INSERT INTO notifications (user_id, title, message, type, is_read) VALUES
    ((SELECT id FROM users WHERE code = 'SV001'),
        'Nhắc nhở học phí HK1 2026-2027', 'Bạn có khoản công nợ 3.600.000đ cần thanh toán trước 15/01/2027.', 'PAYMENT', FALSE),
    ((SELECT id FROM users WHERE code = 'SV001'),
        'Cấp quyền đọc sách điện tử', 'Bạn đã được cấp quyền truy cập giáo trình Nhập môn Cơ sở dữ liệu.', 'EBOOK', TRUE);

INSERT INTO surveys (title, description, target_role, start_date, end_date, is_active) VALUES
    ('Khảo sát chất lượng giảng dạy HK1 2026-2027',
        'Thu thập ý kiến đóng góp của sinh viên nhằm nâng cao chất lượng bài giảng.',
        'STUDENT', '2026-12-01', '2027-01-15', TRUE);

INSERT INTO survey_questions (survey_id, question_text, question_type, options_json, sort_order)
SELECT s.id, 'Bạn đánh giá thế nào về chất lượng nội dung bài giảng?', 'RATING', NULL, 1
FROM surveys s WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';

INSERT INTO survey_questions (survey_id, question_text, question_type, options_json, sort_order)
SELECT s.id, 'Bạn thường học trên LMS vào khung giờ nào?', 'SINGLE_CHOICE',
    '["Sáng (6h-12h)", "Chiều (12h-18h)", "Tối (18h-23h)", "Đêm (sau 23h)"]', 2
FROM surveys s WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';

INSERT INTO survey_questions (survey_id, question_text, question_type, options_json, sort_order)
SELECT s.id, 'Đề xuất cải thiện thêm cho hệ thống LMS:', 'TEXT', NULL, 3
FROM surveys s WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';

-- SV002 đã trả lời (SV001 để trống để test API nộp khảo sát)
INSERT INTO survey_responses (survey_id, question_id, user_id, rating_value, answer_text)
SELECT s.id, sq.id, u.id, 5, NULL
FROM surveys s
JOIN survey_questions sq ON sq.survey_id = s.id AND sq.sort_order = 1
JOIN users u ON u.code = 'SV002'
WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';

INSERT INTO survey_responses (survey_id, question_id, user_id, rating_value, answer_text)
SELECT s.id, sq.id, u.id, NULL, 'Tối (18h-23h)'
FROM surveys s
JOIN survey_questions sq ON sq.survey_id = s.id AND sq.sort_order = 2
JOIN users u ON u.code = 'SV002'
WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';

INSERT INTO survey_responses (survey_id, question_id, user_id, rating_value, answer_text)
SELECT s.id, sq.id, u.id, NULL, 'Giao diện rõ ràng, nên bổ sung thêm bài tập trắc nghiệm.'
FROM surveys s
JOIN survey_questions sq ON sq.survey_id = s.id AND sq.sort_order = 3
JOIN users u ON u.code = 'SV002'
WHERE s.title = 'Khảo sát chất lượng giảng dạy HK1 2026-2027';