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