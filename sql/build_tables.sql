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