CREATE USER 'final_exam_20225248'@'localhost' identified by 'case01';
CREATE DATABASE final_db_20225248_CASE01; --
grant all privileges on final_db_20225248_CASE01.* to 'final_exam_20225248'@'localhost';

-- ========================================================================================================
-- ========================================================================================================
USE final_db_20225248_CASE01;
CREATE TABLE analyst (
    analyst_id INT PRIMARY KEY,
    name VARCHAR(50),
    email VARCHAR(100) 
);

CREATE TABLE case_info (
    case_info_id INT PRIMARY KEY,
    case_info_name VARCHAR(150),
    assigned_analyst_id INT,
    FOREIGN KEY (assigned_analyst_id) REFERENCES analyst(analyst_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE evidence (
    evidence_id VARCHAR(100) PRIMARY KEY,
    case_info_id INT,
    source_name VARCHAR(100),
    recovery_method VARCHAR(100),
    FOREIGN KEY (case_info_id) REFERENCES case_info(case_info_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE tag_master (
    tag_id INT AUTO_INCREMENT PRIMARY KEY,
    tag_name VARCHAR(50),
    color VARCHAR(20)
);

CREATE TABLE evidence_tag (
    tag_link_id INT AUTO_INCREMENT PRIMARY KEY,
    evidence_id VARCHAR(100),
    tag_id INT,
    created_by INT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (evidence_id) REFERENCES evidence(evidence_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tag_master(tag_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES analyst(analyst_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);

CREATE TABLE evidence_comment (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    evidence_id VARCHAR(100),
    created_by INT,
    comment_content TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (evidence_id) REFERENCES evidence(evidence_id)
        ON UPDATE CASCADE ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES analyst(analyst_id)
        ON UPDATE CASCADE ON DELETE SET NULL
);
-- ========================================================================================================
-- ========================================================================================================
USE final_db_20225248_CASE01;

INSERT INTO analyst (analyst_id, name, email) VALUES
(2, 'alice', 'alice@police.co.kr'),
(3, 'bob', 'bob@police.co.kr');

INSERT INTO case_info (case_info_id, case_info_name, assigned_analyst_id) VALUES
(2, 'chadwick_ipad', 2),
(3, 'chadwick_icloud', 3);

INSERT INTO tag_master (tag_id, tag_name, color) VALUES
(1, 'important', '#E53E3E'),
(2, 'review', '#3182CE'),
(3, 'needs-verification', '#D69E2E'),
(4, 'follow-up', '#DD6B20'),
(5, 'duplicate', '#718096');

INSERT INTO evidence (evidence_id, case_info_id, source_name, recovery_method) VALUES
('t001', 2, 'Safari History', 'Carving'),
('t002', 2, 'Safari History', 'Carving'),
('t003', 2, 'Safari History', 'Carving'),
('t004', 3, 'Safari History', 'Carving'),
('t005', 3, 'Safari History', 'Carving'),
('t006', 2, 'Apple Health Steps', 'Parsing'),
('t007', 2, 'Apple Health Steps', 'Parsing'),
('t008', 3, 'Apple Health Steps', 'Parsing'),
('t009', 3, 'Apple Health Steps', 'Parsing'),
('t010', 3, 'Apple Health Steps', 'Parsing');

INSERT INTO evidence_tag (evidence_id, tag_id, created_by) VALUES
('t001', 1, 2),
('t001', 2, 3), 
('t002', 2, 2),
('t003', 3, 2),
('t004', 1, 3),
('t005', 4, 3),
('t006', 2, 2), 
('t007', 5, 2), 
('t008', 1, 3),
('t009', 3, 3),
('t009', 4, 2), 
('t010', 2, 3); 

INSERT INTO evidence_comment (evidence_id, created_by, comment_content) VALUES
('t001', 2, '우선 검토 대상'),
('t001', 3, '테스트!!'),
('t002', 2, '유사 방문 패턴'),
('t003', 2, '타임스탬프 교차검증 필요'),
('t004', 3, '의심 로그인 경로'),
('t005', 3, '추가 URL 추적 필요'),
('t006', 2, '야간 이동 구간 확인'),
('t007', 2, '중복 수집 의심'),
('t008', 3, '사건일자 일치'),
('t009', 3, '워치 연동 확인'),
('t009', 2, '걸음수 급증 확인'),
('t010', 3, '패턴 정상화 재확인');

SELECT *
from analyst;
SELECT *
from case_info;
SELECT *
from evidence;
SELECT *
from evidence_comment;
SELECT *
from evidence_tag;
SELECT *
from tag_master;

CREATE OR REPLACE VIEW v_system_summary AS
SELECT
    (SELECT COUNT(*) FROM evidence)        AS evidence_count,
    (SELECT COUNT(*) FROM evidence_tag)    AS tag_count,
    (SELECT COUNT(*) FROM evidence_comment) AS comment_count,
    (SELECT COUNT(*) FROM case_info)       AS case_info_count,
    (SELECT COUNT(*) FROM analyst)         AS analyst_count;-- 1. 추가하기 전 실행 및 스크린샷
SELECT * FROM v_system_summary;-- 2. artifacts.sql 실행하여 데이터 및 테이블 추가, 재실행 
SELECT * FROM v_system_summary;

-- ========================================================================================================
-- ========================================================================================================
USE final_db_20225248_CASE01;

SELECT * FROM evidence_comment;

UPDATE evidence_comment
SET comment_content = 'UTC 변환 검증 필요'
WHERE evidence_id = 't003' AND comment_content = '타임스탬프 교차검증 필요';

SELECT * 
FROM evidence_comment
WHERE evidence_id = 't003';

DELETE FROM evidence_comment
WHERE evidence_id = 't001' AND comment_content = '테스트!!';

select *
from evidence_comment;

UPDATE evidence_tag
JOIN tag_master a ON a.tag_id = evidence_tag.tag_id
JOIN tag_master b ON b.tag_name = 'review'
SET evidence_tag.tag_id = b.tag_id
WHERE evidence_tag.evidence_id = 't008' AND a.tag_name = 'important';

SELECT et.evidence_id, tm.tag_name
FROM evidence_tag et
JOIN tag_master tm ON tm.tag_id = et.tag_id
WHERE et.evidence_id = 't008';
-- ========================================================================================================
-- ========================================================================================================
USE final_db_20225248_case01;

SELECT DATE(start_utc) AS peak_date
FROM apple_health_steps
GROUP BY DATE(start_utc)
HAVING SUM(steps_taken) = (
    SELECT MAX(total_steps)
    FROM (
        SELECT SUM(steps_taken) AS total_steps
        FROM apple_health_steps
        GROUP BY DATE(start_utc)
    ) AS daily_summary
);

SELECT web_history.title AS web_title, reddit.title AS post_title, reddit.subreddit
FROM safari_history AS web_history
JOIN reddit_posts AS reddit ON web_history.title = reddit.title
WHERE web_history.url LIKE '%reddit.com%'
ORDER BY web_history.last_visited_utc DESC;

SELECT sent_utc AS time, sender, recipients, message
FROM ios_imessage_sms_mms
WHERE sender LIKE '%Rocco%' OR recipients LIKE '%Rocco%'
ORDER BY time ASC;

SELECT sender AS chat_partner, COUNT(*) AS total_messages
FROM snapchat_chat_messages
WHERE sender != 'chadwickgaming'
GROUP BY chat_partner
HAVING total_messages >= 10;

SELECT msg_utc AS timestamp, sender, message
FROM snapchat_chat_messages
WHERE (sender = 'myai' OR recipients = 'myai')
ORDER BY timestamp ASC;
