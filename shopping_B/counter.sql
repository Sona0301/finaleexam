USE shopping;

CREATE TABLE IF NOT EXISTS counter (
    id INT PRIMARY KEY,
    views BIGINT NOT NULL DEFAULT 0
);

INSERT IGNORE INTO counter (id, views)
VALUES (1, 0);