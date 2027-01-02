-- 只在自己的全新測試庫內，親自註冊 ab_demo_admin 並確認它是唯一會員後執行。
USE chaphang_ab_test;
SET @only_user = (SELECT IF(COUNT(*)=1,MIN(member_id),NULL) FROM members);
UPDATE members SET `role`='admin' WHERE member_id=@only_user AND BINARY username='ab_demo_admin';
SELECT member_id,username,`role` FROM members;
-- 登出再登入，角色才會更新。若未變成 admin，先確認帳號與測試庫內會員數。
