USE shopping;

ALTER TABLE members
ADD COLUMN role ENUM('member', 'admin')
NOT NULL DEFAULT 'member';