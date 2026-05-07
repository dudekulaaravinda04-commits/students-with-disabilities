-- =====================================================
-- DATABASE: inclusive_learning
-- DESCRIPTION: Working database for Inclusive Learning Platform
-- =====================================================

-- Drop and create database
DROP DATABASE IF EXISTS inclusive_learning;
CREATE DATABASE inclusive_learning;
USE inclusive_learning;

-- =====================================================
-- TABLE: users
-- =====================================================
CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    fullname VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    disability_type VARCHAR(50) DEFAULT 'none',
    accessibility_needs TEXT,
    profile_picture VARCHAR(500) DEFAULT NULL,
    email_verified TINYINT(1) DEFAULT 0,
    verification_token VARCHAR(255) DEFAULT NULL,
    reset_token VARCHAR(255) DEFAULT NULL,
    reset_token_expiry DATETIME DEFAULT NULL,
    last_login DATETIME DEFAULT NULL,
    is_active TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_disability_type (disability_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: user_preferences
-- =====================================================
CREATE TABLE user_preferences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    font_size VARCHAR(20) DEFAULT 'medium',
    high_contrast TINYINT(1) DEFAULT 0,
    dyslexic_font TINYINT(1) DEFAULT 0,
    screen_reader TINYINT(1) DEFAULT 0,
    auto_captions TINYINT(1) DEFAULT 1,
    audio_descriptions TINYINT(1) DEFAULT 0,
    keyboard_navigation TINYINT(1) DEFAULT 1,
    reduce_motion TINYINT(1) DEFAULT 0,
    line_height DECIMAL(3,2) DEFAULT 1.5,
    preferred_language VARCHAR(10) DEFAULT 'en',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: resources
-- =====================================================
CREATE TABLE resources (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    resource_type VARCHAR(50) NOT NULL,
    category VARCHAR(50) DEFAULT NULL,
    difficulty_level VARCHAR(50) DEFAULT 'all_levels',
    file_path VARCHAR(500) DEFAULT NULL,
    external_link VARCHAR(500) DEFAULT NULL,
    thumbnail_path VARCHAR(500) DEFAULT NULL,
    accessibility_features TEXT,
    transcript_text LONGTEXT,
    captions_file VARCHAR(500) DEFAULT NULL,
    audio_description_file VARCHAR(500) DEFAULT NULL,
    sign_language_video VARCHAR(500) DEFAULT NULL,
    duration INT DEFAULT NULL,
    file_size INT DEFAULT NULL,
    downloads_count INT DEFAULT 0,
    views_count INT DEFAULT 0,
    rating DECIMAL(3,2) DEFAULT 0,
    is_featured TINYINT(1) DEFAULT 0,
    is_published TINYINT(1) DEFAULT 1,
    uploaded_by INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_resource_type (resource_type),
    INDEX idx_category (category),
    INDEX idx_is_published (is_published),
    INDEX idx_is_featured (is_featured),
    FULLTEXT INDEX idx_search (title, description, accessibility_features)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: user_progress
-- =====================================================
CREATE TABLE user_progress (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    resource_id INT NOT NULL,
    progress_percentage INT DEFAULT 0,
    status VARCHAR(20) DEFAULT 'not_started',
    last_position INT DEFAULT 0,
    score DECIMAL(5,2) DEFAULT NULL,
    time_spent INT DEFAULT 0,
    completed_at DATETIME DEFAULT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_resource (user_id, resource_id),
    INDEX idx_status (status),
    INDEX idx_progress (progress_percentage)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: user_achievements
-- =====================================================
CREATE TABLE user_achievements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    achievement_type VARCHAR(50) NOT NULL,
    achievement_name VARCHAR(100) NOT NULL,
    description TEXT,
    badge_icon VARCHAR(500) DEFAULT NULL,
    points INT DEFAULT 0,
    achieved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_achievements (user_id, achievement_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: learning_paths
-- =====================================================
CREATE TABLE learning_paths (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    difficulty_level VARCHAR(50) DEFAULT 'beginner',
    estimated_duration INT DEFAULT NULL,
    thumbnail_path VARCHAR(500) DEFAULT NULL,
    is_published TINYINT(1) DEFAULT 1,
    created_by INT DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_difficulty_level (difficulty_level),
    INDEX idx_is_published (is_published)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: learning_path_resources
-- =====================================================
CREATE TABLE learning_path_resources (
    id INT AUTO_INCREMENT PRIMARY KEY,
    learning_path_id INT NOT NULL,
    resource_id INT NOT NULL,
    order_index INT NOT NULL,
    is_required TINYINT(1) DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (learning_path_id) REFERENCES learning_paths(id) ON DELETE CASCADE,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    UNIQUE KEY unique_path_resource (learning_path_id, resource_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: user_learning_paths
-- =====================================================
CREATE TABLE user_learning_paths (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    learning_path_id INT NOT NULL,
    status VARCHAR(20) DEFAULT 'enrolled',
    enrolled_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME DEFAULT NULL,
    progress_percentage INT DEFAULT 0,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (learning_path_id) REFERENCES learning_paths(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_learning_path (user_id, learning_path_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: resource_reviews
-- =====================================================
CREATE TABLE resource_reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    resource_id INT NOT NULL,
    user_id INT NOT NULL,
    rating INT,
    review TEXT,
    accessibility_feedback TEXT,
    is_approved TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (resource_id) REFERENCES resources(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY unique_user_resource_review (user_id, resource_id),
    INDEX idx_rating (rating),
    INDEX idx_is_approved (is_approved),
    CHECK (rating >= 1 AND rating <= 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: contact_messages
-- =====================================================
CREATE TABLE contact_messages (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    subject VARCHAR(200) DEFAULT NULL,
    message TEXT NOT NULL,
    accessibility_format TINYINT(1) DEFAULT 0,
    status VARCHAR(20) DEFAULT 'unread',
    admin_notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_status (status),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: forum_topics
-- =====================================================
CREATE TABLE forum_topics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    content TEXT NOT NULL,
    category VARCHAR(50) DEFAULT NULL,
    is_pinned TINYINT(1) DEFAULT 0,
    is_locked TINYINT(1) DEFAULT 0,
    is_published TINYINT(1) DEFAULT 1,
    views_count INT DEFAULT 0,
    replies_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_category (category),
    INDEX idx_is_pinned (is_pinned),
    FULLTEXT INDEX idx_search (title, content)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: forum_replies
-- =====================================================
CREATE TABLE forum_replies (
    id INT AUTO_INCREMENT PRIMARY KEY,
    topic_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    is_solution TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (topic_id) REFERENCES forum_topics(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_topic_id (topic_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: notifications
-- =====================================================
CREATE TABLE notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    type VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT,
    link VARCHAR(500) DEFAULT NULL,
    is_read TINYINT(1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_read (user_id, is_read)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- TABLE: activity_logs
-- =====================================================
CREATE TABLE activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT DEFAULT NULL,
    action VARCHAR(100) NOT NULL,
    details TEXT,
    ip_address VARCHAR(45) DEFAULT NULL,
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_user_id (user_id),
    INDEX idx_action (action)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- =====================================================
-- INSERT SAMPLE DATA
-- =====================================================

-- Insert users (password: password123)
INSERT INTO users (fullname, email, password, disability_type, accessibility_needs, email_verified, is_active) VALUES
('John Smith', 'john@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'visual', 'Needs screen reader support and high contrast mode', 1, 1),
('Sarah Johnson', 'sarah@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'hearing', 'Requires captions and transcripts for all video content', 1, 1),
('Michael Brown', 'michael@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'learning', 'Dyslexic font preferred, step-by-step instructions', 1, 1),
('Emily Davis', 'emily@example.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'physical', 'Voice control support needed', 1, 1);

-- Insert user preferences
INSERT INTO user_preferences (user_id, font_size, high_contrast, dyslexic_font, auto_captions) VALUES
(1, 'large', 1, 0, 1),
(2, 'medium', 0, 0, 1),
(3, 'large', 0, 1, 1),
(4, 'medium', 0, 0, 1);

-- Insert resources
INSERT INTO resources (title, description, resource_type, category, difficulty_level, accessibility_features, is_published, is_featured) VALUES
('Introduction to Accessible Design', 'Learn the fundamentals of creating accessible digital content for all users.', 'video', 'Web Development', 'beginner', 'Captions, audio descriptions, transcripts available', 1, 1),
('Screen Reader Basics', 'Comprehensive guide to using screen readers effectively for web navigation.', 'document', 'Assistive Technology', 'beginner', 'Screen reader compatible, alt text included, keyboard navigation', 1, 1),
('Sign Language Fundamentals', 'Interactive course on basic sign language communication for beginners.', 'interactive', 'Communication', 'beginner', 'Video demonstrations, text alternatives, quizzes', 1, 1),
('Accessible Mathematics', 'Audio-based learning for mathematical concepts using descriptive narration.', 'audio', 'Mathematics', 'intermediate', 'Clear narration, downloadable transcripts, practice exercises', 1, 0),
('Web Accessibility Guidelines WCAG 2.1', 'Understanding WCAG 2.1 guidelines and how to implement them.', 'document', 'Web Development', 'intermediate', 'Screen reader friendly, clear structure, examples', 1, 1),
('Voice Control Computing', 'Learn to use voice commands for computer navigation and productivity.', 'video', 'Assistive Technology', 'beginner', 'Captions, voice control demonstrations, transcripts', 1, 0);

-- Insert user progress
INSERT INTO user_progress (user_id, resource_id, progress_percentage, status, time_spent) VALUES
(1, 1, 100, 'completed', 45),
(1, 2, 75, 'in_progress', 30),
(2, 1, 100, 'completed', 40),
(2, 3, 50, 'in_progress', 60),
(3, 2, 100, 'completed', 25),
(3, 4, 30, 'in_progress', 20),
(4, 5, 100, 'completed', 55);

-- Insert achievements
INSERT INTO user_achievements (user_id, achievement_type, achievement_name, points) VALUES
(1, 'first_resource', 'First Steps', 100),
(1, 'time_milestone', 'Dedicated Learner', 200),
(2, 'first_resource', 'First Steps', 100),
(3, 'first_resource', 'First Steps', 100),
(4, 'first_resource', 'First Steps', 100);

-- Insert learning paths
INSERT INTO learning_paths (title, description, difficulty_level, estimated_duration, is_published) VALUES
('Assistive Technology Fundamentals', 'Learn the basics of various assistive technologies', 'beginner', 10, 1),
('Web Accessibility Mastery', 'Comprehensive guide to creating accessible websites', 'intermediate', 20, 1),
('Inclusive Education Strategies', 'Strategies for educators to create inclusive learning environments', 'beginner', 15, 1);

-- Insert learning path resources
INSERT INTO learning_path_resources (learning_path_id, resource_id, order_index, is_required) VALUES
(1, 2, 1, 1),
(1, 6, 2, 1),
(2, 1, 1, 1),
(2, 5, 2, 1);

-- Insert reviews
INSERT INTO resource_reviews (resource_id, user_id, rating, review, accessibility_feedback, is_approved) VALUES
(1, 1, 5, 'Excellent course! Very helpful.', 'Captions were accurate', 1),
(1, 2, 4, 'Good content, could use more examples.', 'Audio descriptions would be helpful', 1),
(3, 2, 5, 'Amazing interactive course!', 'Very accessible', 1);

-- Insert contact messages
INSERT INTO contact_messages (name, email, subject, message, status, accessibility_format) VALUES
('John Smith', 'john@example.com', 'Resource Request', 'Do you have resources for learning Braille?', 'read', 1),
('Sarah Johnson', 'sarah@example.com', 'Captioning Issue', 'Some videos are missing accurate captions.', 'unread', 1);

-- Insert forum topics
INSERT INTO forum_topics (user_id, title, content, category, is_pinned, views_count, replies_count) VALUES
(1, 'Tips for using screen readers effectively', 'I have been using NVDA for a month. Any tips for faster navigation?', 'assistive_technology', 1, 156, 2),
(2, 'Recommendations for captioning tools', 'Looking for good auto-captioning tools. Any suggestions?', 'accessibility', 0, 89, 1);

-- Insert forum replies
INSERT INTO forum_replies (topic_id, user_id, content, is_solution) VALUES
(1, 2, 'Try using quick navigation keys. H for headings, T for tables.', 0),
(1, 3, 'Use element list with NVDA+F7 for quick navigation.', 1),
(2, 4, 'YouTube auto-caption works well, but try Rev for professional work.', 1);

-- Insert notifications
INSERT INTO notifications (user_id, type, title, message, link, is_read) VALUES
(1, 'achievement', 'Achievement Unlocked!', 'You earned the "First Steps" achievement!', '/dashboard.php', 0),
(2, 'resource', 'New Resource Available', 'A new accessible mathematics course has been added.', '/resources.php', 0),
(3, 'reminder', 'Continue Your Learning', 'You are 75% through "Screen Reader Basics".', '/dashboard.php', 0);

-- Insert activity logs
INSERT INTO activity_logs (user_id, action, details, ip_address) VALUES
(1, 'login', 'User logged in successfully', '192.168.1.100'),
(1, 'resource_view', 'Viewed resource: Introduction to Accessible Design', '192.168.1.100'),
(2, 'search', 'Searched for: accessible documents', '192.168.1.101');

-- =====================================================
-- CREATE VIEWS
-- =====================================================

CREATE OR REPLACE VIEW user_activity_summary AS
SELECT 
    u.id as user_id,
    u.fullname,
    u.email,
    u.disability_type,
    COUNT(DISTINCT up.resource_id) as resources_started,
    COUNT(DISTINCT CASE WHEN up.status = 'completed' THEN up.resource_id END) as resources_completed,
    COALESCE(SUM(up.time_spent), 0) as total_time_spent,
    MAX(up.updated_at) as last_activity
FROM users u
LEFT JOIN user_progress up ON u.id = up.user_id
WHERE u.is_active = 1
GROUP BY u.id, u.fullname, u.email, u.disability_type;

CREATE OR REPLACE VIEW popular_resources AS
SELECT 
    r.id,
    r.title,
    r.resource_type,
    r.category,
    r.views_count,
    r.downloads_count,
    COUNT(DISTINCT up.user_id) as enrolled_users,
    COALESCE(AVG(rr.rating), 0) as avg_rating
FROM resources r
LEFT JOIN user_progress up ON r.id = up.resource_id
LEFT JOIN resource_reviews rr ON r.id = rr.resource_id AND rr.is_approved = 1
WHERE r.is_published = 1
GROUP BY r.id, r.title, r.resource_type, r.category, r.views_count, r.downloads_count
ORDER BY r.views_count DESC;

-- =====================================================
-- CREATE STORED PROCEDURES
-- =====================================================

DELIMITER //

CREATE PROCEDURE GetUserRecommendations(IN p_user_id INT)
BEGIN
    SELECT r.* 
    FROM resources r
    WHERE r.is_published = 1
    AND r.id NOT IN (
        SELECT resource_id 
        FROM user_progress 
        WHERE user_id = p_user_id AND status = 'completed'
    )
    ORDER BY r.rating DESC, r.views_count DESC
    LIMIT 5;
END//

CREATE PROCEDURE CalculateUserAchievements(IN p_user_id INT)
BEGIN
    DECLARE completed_count INT;
    DECLARE total_time INT;
    
    SELECT COUNT(*) INTO completed_count 
    FROM user_progress 
    WHERE user_id = p_user_id AND status = 'completed';
    
    SELECT SUM(time_spent) INTO total_time 
    FROM user_progress 
    WHERE user_id = p_user_id;
    
    IF completed_count >= 1 THEN
        INSERT IGNORE INTO user_achievements (user_id, achievement_type, achievement_name, points)
        VALUES (p_user_id, 'first_resource', 'First Steps', 100);
    END IF;
    
    IF total_time >= 600 THEN
        INSERT IGNORE INTO user_achievements (user_id, achievement_type, achievement_name, points)
        VALUES (p_user_id, 'time_milestone', 'Dedicated Learner', 200);
    END IF;
END//

DELIMITER ;

-- =====================================================
-- CREATE TRIGGERS
-- =====================================================

DELIMITER //

CREATE TRIGGER update_user_progress_timestamp
BEFORE UPDATE ON user_progress
FOR EACH ROW
BEGIN
    SET NEW.updated_at = CURRENT_TIMESTAMP;
    
    IF NEW.progress_percentage >= 100 AND OLD.progress_percentage < 100 THEN
        SET NEW.status = 'completed';
        SET NEW.completed_at = CURRENT_TIMESTAMP;
    END IF;
    
    IF NEW.progress_percentage > 0 AND NEW.progress_percentage < 100 AND OLD.status = 'not_started' THEN
        SET NEW.status = 'in_progress';
    END IF;
END//

CREATE TRIGGER log_resource_access
AFTER INSERT ON user_progress
FOR EACH ROW
BEGIN
    INSERT INTO activity_logs (user_id, action, details)
    VALUES (NEW.user_id, 'resource_start', CONCAT('Started resource ID: ', NEW.resource_id));
END//

CREATE TRIGGER update_forum_reply_count
AFTER INSERT ON forum_replies
FOR EACH ROW
BEGIN
    UPDATE forum_topics 
    SET replies_count = replies_count + 1,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = NEW.topic_id;
END//

DELIMITER ;

-- =====================================================
-- VERIFICATION QUERIES
-- =====================================================

SELECT 'Database created successfully!' as Status;
SELECT COUNT(*) as Total_Users FROM users;
SELECT COUNT(*) as Total_Resources FROM resources;
SELECT COUNT(*) as Total_Progress_Records FROM user_progress;

-- =====================================================
-- END OF SCRIPT
-- =====================================================