CREATE DATABASE BTTH_SS12;
USE BTTH_SS12;

-- BẢNG USERS
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- BẢNG POSTS
CREATE TABLE Posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_posts_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE
);

-- BẢNG COMMENTS
CREATE TABLE Comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_comments_post
        FOREIGN KEY (post_id)
        REFERENCES Posts(post_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_comments_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE
);

-- BẢNG FRIENDS
CREATE TABLE Friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status VARCHAR(20) NOT NULL,
    CONSTRAINT pk_friends PRIMARY KEY (user_id, friend_id),
    CONSTRAINT fk_friends_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_friends_friend
        FOREIGN KEY (friend_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT chk_friends_status
        CHECK (status IN ('pending', 'accepted'))
);

-- BẢNG LIKES
CREATE TABLE Likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    CONSTRAINT pk_likes PRIMARY KEY (user_id, post_id),
    CONSTRAINT fk_likes_user
        FOREIGN KEY (user_id)
        REFERENCES Users(user_id)
        ON DELETE CASCADE,
    CONSTRAINT fk_likes_post
        FOREIGN KEY (post_id)
        REFERENCES Posts(post_id)
        ON DELETE CASCADE
);

-- I. Mức độ trung bình:
-- Bài 1:
-- 1. TẠO BẢNG USERS
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- 2. THÊM NGƯỜI DÙNG (ĐĂNG KÝ TÀI KHOẢN)
INSERT INTO Users (username, password, email)
VALUES
('alice', '123456', 'alice@gmail.com'),
('bob', 'abcdef', 'bob@gmail.com'),
('charlie', 'pass123', 'charlie@gmail.com');

-- 3. HIỂN THỊ DANH SÁCH NGƯỜI DÙNG
SELECT * FROM Users;

-- Bài 2:
-- 1. TẠO VIEW HỒ SƠ CÔNG KHAI
DROP VIEW IF EXISTS vw_public_users;

CREATE VIEW vw_public_users AS
SELECT
    user_id,
    username,
    created_at
FROM Users;

-- 2. SELECT TỪ VIEW
SELECT * FROM vw_public_users;

-- 3. SO SÁNH VỚI SELECT TRỰC TIẾP
SELECT * FROM Users;

-- Bài 3:
-- 1. TẠO INDEX TỐI ƯU TÌM KIẾM
CREATE INDEX idx_users_username ON Users(username);

-- 2. TRUY VẤN TÌM KIẾM NGƯỜI DÙNG
SELECT * FROM Users
WHERE username = 'alice';

-- 3. PHÂN TÍCH HIỆU NĂNG (MINH HỌA)
-- Truy vấn có INDEX:
EXPLAIN SELECT * FROM Users WHERE username = 'alice';

-- II. Mức độ khá
-- BÀI 4 – STORED PROCEDURE ĐĂNG BÀI
DROP PROCEDURE IF EXISTS sp_create_post;
DELIMITER $$

CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT
)
BEGIN
    -- Kiểm tra user tồn tại
    IF EXISTS (SELECT 1 FROM Users WHERE user_id = p_user_id) THEN
        INSERT INTO Posts (user_id, content)
        VALUES (p_user_id, p_content);
    ELSE
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User không tồn tại';
    END IF;
END$$
DELIMITER ;

-- GỌI PROCEDURE
CALL sp_create_post(1, 'Bài viết đầu tiên của Alice');
CALL sp_create_post(2, 'Xin chào, tôi là Bob');

-- BÀI 5 – VIEW NEWS FEED (7 NGÀY GẦN NHẤT)
DROP VIEW IF EXISTS vw_recent_posts;

CREATE VIEW vw_recent_posts AS
SELECT
    p.post_id,
    u.username,
    p.content,
    p.created_at
FROM Posts p
JOIN Users u ON p.user_id = u.user_id
WHERE p.created_at >= NOW() - INTERVAL 7 DAY
ORDER BY p.created_at DESC;

-- HIỂN THỊ NEWS FEED
SELECT * FROM vw_recent_posts;

-- BÀI 6 – TỐI ƯU TRUY VẤN BÀI VIẾT

-- INDEX ĐƠN
CREATE INDEX idx_posts_user_id ON Posts(user_id);

-- COMPOSITE INDEX
CREATE INDEX idx_posts_user_created
ON Posts(user_id, created_at);

-- TRUY VẤN: XEM BÀI VIẾT CỦA 1 USER
SELECT *
FROM Posts
WHERE user_id = 1
ORDER BY created_at DESC;

-- PHÂN TÍCH HIỆU NĂNG
EXPLAIN
SELECT *
FROM Posts
WHERE user_id = 1
ORDER BY created_at DESC;

-- =====================================================
-- BÀI 7 – STORED PROCEDURE THỐNG KÊ BÀI VIẾT
-- =====================================================
DROP PROCEDURE IF EXISTS sp_count_posts;
DELIMITER $$

CREATE PROCEDURE sp_count_posts(
    IN p_user_id INT,
    OUT p_total INT
)
BEGIN
    SELECT COUNT(*) INTO p_total
    FROM Posts
    WHERE user_id = p_user_id;
END$$
DELIMITER ;

-- GỌI PROCEDURE & XEM KẾT QUẢ
SET @total_posts = 0;
CALL sp_count_posts(1, @total_posts);
SELECT @total_posts AS total_posts_of_user;

-- III. Mức độ giỏi
-- BÀI 8 – VIEW WITH CHECK OPTION - QUẢN TRỊ NGƯỜI DÙNG
DROP VIEW IF EXISTS vw_active_users;

CREATE VIEW vw_active_users AS
SELECT
    user_id,
    username,
    email,
    status
FROM Users
WHERE status = 'active'
WITH CHECK OPTION;

-- INSERT HỢP LỆ (THÀNH CÔNG)
INSERT INTO vw_active_users (username, email, status)
VALUES ('david', 'david@gmail.com', 'active');

-- UPDATE HỢP LỆ
UPDATE vw_active_users
SET email = 'alice_new@gmail.com'
WHERE user_id = 1;

-- BÀI 9 – STORED PROCEDURE KẾT BẠN
DROP TABLE IF EXISTS Friends;

CREATE TABLE Friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status VARCHAR(20) DEFAULT 'pending',
    PRIMARY KEY (user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (friend_id) REFERENCES Users(user_id) ON DELETE CASCADE
);

DROP PROCEDURE IF EXISTS sp_add_friend;
DELIMITER $$

CREATE PROCEDURE sp_add_friend(
    IN p_user_id INT,
    IN p_friend_id INT
)
BEGIN
    IF p_user_id = p_friend_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Không thể kết bạn với chính mình';
    ELSE
        INSERT INTO Friends (user_id, friend_id, status)
        VALUES (p_user_id, p_friend_id, 'pending');
    END IF;
END$$
DELIMITER ;

-- GỬI LỜI MỜI KẾT BẠN
CALL sp_add_friend(1, 2);

-- BÀI 10 – GỢI Ý BẠN BÈ (PROCEDURE NÂNG CAO)
DROP PROCEDURE IF EXISTS sp_suggest_friends;
DELIMITER $$

CREATE PROCEDURE sp_suggest_friends(
    IN p_user_id INT,
    INOUT p_limit INT
)
BEGIN
    DECLARE counter INT DEFAULT 0;

    CREATE TEMPORARY TABLE IF NOT EXISTS temp_suggest (
        suggested_user INT
    );

    WHILE counter < p_limit DO
        INSERT INTO temp_suggest (suggested_user)
        SELECT user_id
        FROM Users
        WHERE user_id != p_user_id
          AND user_id NOT IN (
              SELECT friend_id FROM Friends WHERE user_id = p_user_id
          )
        LIMIT 1;

        SET counter = counter + 1;
    END WHILE;

    SELECT * FROM temp_suggest;
END$$
DELIMITER ;

-- GỢI Ý 2 BẠN BÈ
SET @limit = 2;
CALL sp_suggest_friends(1, @limit);

-- BÀI 11 – THỐNG KÊ TƯƠNG TÁC (BẢNG XẾP HẠNG)
DROP TABLE IF EXISTS Likes;

CREATE TABLE Likes (
    user_id INT,
    post_id INT,
    PRIMARY KEY (user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (post_id) REFERENCES Posts(post_id)
);

-- INDEX TỐI ƯU
CREATE INDEX idx_likes_post_id ON Likes(post_id);

-- VIEW TOP 5 BÀI VIẾT NHIỀU LIKE NHẤT
DROP VIEW IF EXISTS vw_top_posts;

CREATE VIEW vw_top_posts AS
SELECT
    p.post_id,
    p.content,
    COUNT(l.post_id) AS total_likes
FROM Posts p
LEFT JOIN Likes l ON p.post_id = l.post_id
GROUP BY p.post_id, p.content
ORDER BY total_likes DESC
LIMIT 5;

-- XEM BẢNG XẾP HẠNG
SELECT * FROM vw_top_posts;