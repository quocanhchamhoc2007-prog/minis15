DROP DATABASE IF EXISTS mini_social_network;
CREATE DATABASE mini_social_network;
USE mini_social_network;

-- bảng users
CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- bảng posts
CREATE TABLE posts (
    post_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content TEXT NOT NULL,
    like_count INT DEFAULT 0,
    comment_count INT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
    REFERENCES users(user_id)
);

-- fulltext search
CREATE FULLTEXT INDEX idx_posts_content
ON posts(content);

-- bảng comments
CREATE TABLE comments (
    comment_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    user_id INT,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (post_id)
    REFERENCES posts(post_id),

    FOREIGN KEY (user_id)
    REFERENCES users(user_id)
);

-- bảng likes
CREATE TABLE likes (
    like_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    post_id INT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    UNIQUE(user_id, post_id),

    FOREIGN KEY (user_id)
    REFERENCES users(user_id),

    FOREIGN KEY (post_id)
    REFERENCES posts(post_id)
);

-- bảng friends
CREATE TABLE friends (
    friendship_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    friend_id INT,
    status VARCHAR(20) DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
    REFERENCES users(user_id),

    FOREIGN KEY (friend_id)
    REFERENCES users(user_id)
);

-- bảng log
CREATE TABLE post_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    post_id INT,
    post_content TEXT,
    deleted_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- users
INSERT INTO users(username, password, email)
VALUES
('alice', '123456', 'alice@gmail.com'),
('bob', '123456', 'bob@gmail.com'),
('charlie', '123456', 'charlie@gmail.com');

-- posts
INSERT INTO posts(user_id, content)
VALUES
(1, 'Hello from Alice'),
(2, 'Learning MySQL Trigger'),
(3, 'Database project is interesting');

-- likes
INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

-- comments
INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Nice post'),
(1, 3, 'Very good'),
(2, 1, 'Keep learning');

-- friends
INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending');
create view view_user_info as 
select user_id , username, email, created_at from users ; 


-- chức năng 2 
delimiter //
create procedure sp_add_user (
in p_usernam varchar(50) ,
in p_pass varchar(200) ,
in p_email varchar(100)
) 
begin
if exists (select 1 from user where username = p_usernam or email = p_email ) then 
select 'bị trùng' as 'thông báo' ;
else 
insert into user(usernam , passwword , email) value (p_usernam,p_pass,p_email) ;
select 'đăng kí thành công' as 'thông báo' ;
end if ;
end // 
delimiter ;


delimiter //
create trigger tg_after_like_insert 
after insert on posts for each row 
begin 
update posts 
set like_count = like_count + 1 
where posts_id = new.posts_id ;
end // 
delimiter ;
delimiter //
create trigger tg_after_like_delete
after delete on posts for each row 
 update posts  
 set like_count = greatest(like_count - 1 ) 
 where posts_id = new.posts_id_id ; 
end // 
delimiter ; 
delimiter //
create trigger tg_after_comment_insert 
after insert on  posts for each row 
update posts
 set comment_count = comment_count  + 1 where posts_id = new.posts_id ;
end // 
delimiter ;
delimiter //
create trigger tg_after_comment_delete 
after delete on  posts for each row 
 update posts  
 set comment_count = greatest( comment_count- 1 ) 
 where posts_id = new.posts_id_id ; 
end // 
delimiter ;

-- chức năng 4 
delimiter //
create procedure sp_user_activity_report()
BEGIN
    SELECT
        u.user_id,
        u.username,
        COUNT( p.post_id) as total_posts,
        COUNT( l.like_id) as total_likes_received,
        COUNT( c.comment_id) as total_comments_received
    from users u
    left join  posts p
        on u.user_id = p.user_id
     left join likes l
        on p.post_id = l.post_id
     left join comments c
        on p.post_id = c.post_id
    group by u.user_id, u.username; 
end // 
delimiter ;

-- chức năng 5 
delimiter //
create procedure sp_delete_user (in p_user_id int) 
begin 
declare exit handler for sqlexception 
rollback ;
select 'thất bại' as 'thông báo' ;
start transaction ;
delete from likes where  post_id IN (select post_id from posts where user_id =p_user_id );
 delete FROM likes
    WHERE user_id = p_user_id;
delete from comments where post_id IN (SELECT post_id FROM posts WHERE user_id = p_user_id);
 delete  from comments
    where user_id = p_user_id;
     delete from friends
    where user_id = p_user_id
       or friend_id = p_user_id;
    delete from posts
    where user_id = p_user_id;
    delete from users
    where user_id = p_user_id;
    commit;
    select 'Xóa tài khoản thành công' AS 'thông báo';
end // 
delimiter ;

-- chức năng 6 
delimiter // 
create trigger tg_before_friend_insert 
before insert on friends for each row 
begin 
if new.user_id = new.friend_id then 
 SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'k gửi cho chínhm ịn ';
end if ;
if exists(select 1 from friends where user_id = new.user_id  and friend_id = new.friend_id ) then 
 SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'đã gửi kết bạn ';
end if ;
 IF EXISTS (
        SELECT 1
        FROM friends
        WHERE user_id = NEW.friend_id
          AND friend_id = NEW.user_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Da ton tai loi moi ket ban nguoc chieu';
    END IF;
end // 
delimiter ; 
