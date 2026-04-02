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