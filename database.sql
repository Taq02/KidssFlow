--
-- Database: `bhp_platform`
--
-- --------------------------------------------------------

--
-- Table structure for table `users`
--
CREATE TABLE `users` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `role` ENUM('admin','parent','child') NOT NULL,
  `username` VARCHAR(100) NOT NULL UNIQUE,
  `email` VARCHAR(255) UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `parent_id` INT(11) DEFAULT NULL, -- Links a child to a parent
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`parent_id`) REFERENCES `users`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `levels` (KG1, KG2, Grade 1)
--
CREATE TABLE `levels` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `name_en` VARCHAR(100) NOT NULL UNIQUE,
  `description_en` TEXT,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `subjects` (English, Math, Science)
--
CREATE TABLE `subjects` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `name_en` VARCHAR(100) NOT NULL UNIQUE,
  `icon_path` VARCHAR(255), -- Path to subject icon for attractive design
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `lessons`
--
CREATE TABLE `lessons` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `level_id` INT(11) NOT NULL,
  `subject_id` INT(11) NOT NULL,
  `title_en` VARCHAR(255) NOT NULL,
  `content_en` TEXT, -- HTML content or description of the lesson
  `video_url` VARCHAR(255),
  `order_index` INT(11) NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`level_id`) REFERENCES `levels`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`subject_id`) REFERENCES `subjects`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `activities` (Quizzes, Games, Interactive tasks)
--
CREATE TABLE `activities` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `lesson_id` INT(11) NOT NULL,
  `title_en` VARCHAR(255) NOT NULL,
  `type` ENUM('quiz','game','drawing') NOT NULL,
  `data_json` JSON, -- Stores activity-specific data (e.g., quiz questions/answers)
  `order_index` INT(11) NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`lesson_id`) REFERENCES `lessons`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `progress` (Tracks child's performance)
--
CREATE TABLE `progress` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `child_id` INT(11) NOT NULL,
  `activity_id` INT(11) NOT NULL,
  `score` INT(11) DEFAULT 0,
  `is_completed` BOOLEAN DEFAULT FALSE,
  `completed_at` DATETIME DEFAULT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `child_activity_unique` (`child_id`, `activity_id`),
  FOREIGN KEY (`child_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`activity_id`) REFERENCES `activities`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `rewards` (Gamification elements)
--
CREATE TABLE `rewards` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `name_en` VARCHAR(100) NOT NULL,
  `points_value` INT(11) NOT NULL,
  `badge_image_path` VARCHAR(255),
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `child_rewards` (Links children to earned rewards)
--
CREATE TABLE `child_rewards` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `child_id` INT(11) NOT NULL,
  `reward_id` INT(11) NOT NULL,
  `earned_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`child_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`reward_id`) REFERENCES `rewards`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
CREATE TABLE IF NOT EXISTS `stories` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `title_en` VARCHAR(255) NOT NULL,
  `description_en` TEXT,
  `cover_image_path` VARCHAR(255),
  `content_path` VARCHAR(255) NOT NULL,
  `content_type` ENUM('text','video') NOT NULL DEFAULT 'text',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;




-- Initial Data Seeding (Optional but highly recommended for a complete project)
--

-- Insert initial levels
INSERT INTO `levels` (`name_en`, `description_en`) VALUES
('KG1', 'Kindergarten 1 - Introduction to basic concepts.'),
('KG2', 'Kindergarten 2 - Building on foundational knowledge.'),
('Grade 1', 'First Grade - Advanced concepts and reading skills.');

-- Insert initial subjects
INSERT INTO `subjects` (`name_en`, `icon_path`) VALUES
('English', '/assets/icons/english.png'),
('Mathematics', '/assets/icons/math.png'),
('Science', '/assets/icons/science.png');

-- Insert an Admin user (Password should be hashed in a real application)
INSERT INTO `users` (`role`, `username`, `email`, `password`) VALUES
('admin', 'admin', 'admin@bhp.com', 'password123'); -- Use a hashed password in CI4

-- Insert a Parent user
INSERT INTO `users` (`role`, `username`, `email`, `password`) VALUES
('parent', 'parent1', 'parent1@bhp.com', 'password123');

-- Insert a Child user linked to parent1 (Assuming parent1 ID is 2)
INSERT INTO `users` (`role`, `username`, `email`, `password`, `parent_id`) VALUES
('child', 'child1', 'child1@bhp.com', 'password123', 2);

--
-- Table structure for table `stories` (قسم القصص)
--
CREATE TABLE `stories` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `title_en` VARCHAR(255) NOT NULL,
  `description_en` TEXT,
  `cover_image_path` VARCHAR(255),
  `content_path` VARCHAR(255) NOT NULL, -- Path to story content file or video URL
  `content_type` ENUM('text','video') NOT NULL DEFAULT 'text',
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  `updated_at` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `contact_messages` (صفحة التواصل)
--
CREATE TABLE `contact_messages` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `phone` VARCHAR(20),
  `message_text` TEXT NOT NULL,
  `is_read` BOOLEAN DEFAULT FALSE,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

--
-- Table structure for table `lesson_progress` (تتبع تقدم الدروس - تم الفهم / أعد المشاهدة)
--
CREATE TABLE `lesson_progress` (
  `id` INT(11) NOT NULL AUTO_INCREMENT,
  `child_id` INT(11) NOT NULL,
  `lesson_id` INT(11) NOT NULL,
  `status` ENUM('understood','revisit') NOT NULL,
  `created_at` DATETIME DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `child_lesson_unique` (`child_id`, `lesson_id`),
  FOREIGN KEY (`child_id`) REFERENCES `users`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`lesson_id`) REFERENCES `lessons`(`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
