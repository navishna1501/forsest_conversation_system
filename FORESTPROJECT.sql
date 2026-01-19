-- =========================================================
-- DATABASE: forest_conservation
-- =========================================================

-- Drop existing database if exists (for clean import)
DROP DATABASE IF EXISTS forest_conservation;

-- Create new database
CREATE DATABASE forest_conservation;
USE forest_conservation;

-- =========================================================
-- USERS TABLE
-- =========================================================
CREATE TABLE users (
  user_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(100) UNIQUE NOT NULL,
  password VARCHAR(255) NOT NULL,
  role ENUM('admin', 'officer') NOT NULL,
  pattern_password VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Default Admin
INSERT INTO users (name, email, password, role, pattern_password)
VALUES ('Priya', 'priya@gmail.com', 'priya@12345', 'admin', 'LURD');

-- Officers
INSERT INTO users (name, email, password, role)
VALUES
('Officer Ramesh', 'ramesh.officer@gmail.com', 'ramesh@123', 'officer'),
('Officer Kavya', 'kavya.officer@gmail.com', 'kavya@123', 'officer');

-- =========================================================
-- PASSWORD CHANGE TABLE
-- =========================================================
CREATE TABLE password_change (
  change_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  old_password VARCHAR(255),
  new_password VARCHAR(255),
  confirm_password VARCHAR(255),
  role ENUM('admin', 'officer'),
  pattern_drawn VARCHAR(255) DEFAULT NULL,
  changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- =========================================================
-- REPORTS TABLE (includes previous & current satellite images)
-- =========================================================
CREATE TABLE reports (
  report_id INT AUTO_INCREMENT PRIMARY KEY,
  admin_id INT NOT NULL,
  officer_id INT DEFAULT NULL,
  previous_satellite_image VARCHAR(255) NOT NULL,  -- before analysis
  current_satellite_image VARCHAR(255) NOT NULL,   -- after analysis
  ndvi_percentage DECIMAL(5,2),
  change_detection_percentage DECIMAL(5,2),
  tree_loss_percentage DECIMAL(5,2),
  report_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  status ENUM('analyzed','sent','received') DEFAULT 'analyzed',
  FOREIGN KEY (admin_id) REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (officer_id) REFERENCES users(user_id) ON DELETE CASCADE
);

INSERT INTO reports 
(admin_id, officer_id, previous_satellite_image, current_satellite_image, ndvi_percentage, change_detection_percentage, tree_loss_percentage, status)
VALUES
(1, 2, 'forest_prev_1.png', 'forest_curr_1.png', 75.32, 10.23, 5.12, 'sent'),
(1, 3, 'forest_prev_2.png', 'forest_curr_2.png', 80.10, 12.05, 6.45, 'sent');

-- =========================================================
-- MESSAGES TABLE
-- =========================================================
CREATE TABLE messages (
  msg_id INT AUTO_INCREMENT PRIMARY KEY,
  sender_id INT NOT NULL,
  receiver_id INT NOT NULL,
  message_text TEXT NOT NULL,
  sent_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL,
  FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (receiver_id) REFERENCES users(user_id) ON DELETE CASCADE
);

INSERT INTO messages (sender_id, receiver_id, message_text)
VALUES
(1, 2, 'Please analyze the latest forest report and provide updates.'),
(2, 1, 'Received, will update soon.');

-- =========================================================
-- EMAIL NOTIFICATIONS TABLE
-- =========================================================
CREATE TABLE email_notifications (
  notify_id INT AUTO_INCREMENT PRIMARY KEY,
  sender_email VARCHAR(100) NOT NULL,
  receiver_email VARCHAR(100) NOT NULL,
  subject VARCHAR(255),
  message_body TEXT,
  sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO email_notifications (sender_email, receiver_email, subject, message_body)
VALUES
('priya@gmail.com', 'ramesh.officer@gmail.com', 'New Report Assigned', 'A new NDVI report with latest satellite images has been assigned for review.');

-- =========================================================
-- FOREST STATUS TABLE
-- =========================================================
CREATE TABLE forest_status (
  status_id INT AUTO_INCREMENT PRIMARY KEY,
  officer_id INT NOT NULL,
  critical_count INT DEFAULT 0,
  stable_count INT DEFAULT 0,
  unstable_count INT DEFAULT 0,
  moderately_stable_count INT DEFAULT 0,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (officer_id) REFERENCES users(user_id) ON DELETE CASCADE
);

INSERT INTO forest_status (officer_id, critical_count, stable_count, unstable_count, moderately_stable_count)
VALUES
(2, 5, 15, 8, 12),
(3, 3, 18, 5, 9);

-- =========================================================
-- ACTIVITY LOGS TABLE
-- =========================================================
CREATE TABLE activity_logs (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  user_id INT NOT NULL,
  action VARCHAR(255) NOT NULL,
  timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

INSERT INTO activity_logs (user_id, action)
VALUES
(1, 'Admin Priya logged in.'),
(2, 'Officer Ramesh viewed the latest NDVI report.');

-- =========================================================
-- ✅ END OF SCRIPT
-- =========================================================
