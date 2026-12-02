-- 模块：系统演示账号、公告、定时任务日志、登录日志、操作日志
-- 演示 ID：sys_user 900001-900099 / sys_notice 900001-900099
--          sys_job_log 900001-900099 / sys_logininfor 900001-900099
--          sys_oper_log 900001-900099

INSERT INTO sys_user
(user_id, dept_id, user_name, nick_name, user_type, email, phonenumber, sex, avatar,
 password, status, del_flag, login_ip, login_date, create_by, create_time,
 update_by, update_time, remark)
VALUES
(900001, 103, 'nurse_zhang', '张护士', '00', 'nurse.zhang@example.com', '13810001001', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-02 08:10:00', 'admin', '2026-11-01 09:00:00', 'admin', '2026-12-02 08:10:00', '演示账号：护理主管'),
(900002, 105, 'nurse_li', '李护士', '00', 'nurse.li@example.com', '13810001002', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-02 08:20:00', 'admin', '2026-11-01 09:05:00', 'admin', '2026-12-02 08:20:00', '演示账号：楼层护士'),
(900003, 103, 'doctor_wang', '王医生', '00', 'doctor.wang@example.com', '13810001003', '0', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-02 08:30:00', 'admin', '2026-11-01 09:10:00', 'admin', '2026-12-02 08:30:00', '演示账号：健康评估医生'),
(900004, 104, 'social_chen', '陈社工', '00', 'social.chen@example.com', '13810001004', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-01 16:20:00', 'admin', '2026-11-01 09:15:00', 'admin', '2026-12-01 16:20:00', '演示账号：活动与心理支持'),
(900005, 106, 'finance_zhao', '赵会计', '00', 'finance.zhao@example.com', '13810001005', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-02 09:00:00', 'admin', '2026-11-01 09:20:00', 'admin', '2026-12-02 09:00:00', '演示账号：费用结算'),
(900006, 107, 'activity_sun', '孙活动', '00', 'activity.sun@example.com', '13810001006', '0', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-01 15:00:00', 'admin', '2026-11-01 09:25:00', 'admin', '2026-12-01 15:00:00', '演示账号：文娱活动'),
(900007, 101, 'reception_zhou', '周前台', '00', 'reception.zhou@example.com', '13810001007', '1', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '0', '0', '127.0.0.1', '2026-12-02 07:50:00', 'admin', '2026-11-01 09:30:00', 'admin', '2026-12-02 07:50:00', '演示账号：来访接待'),
(900008, 102, 'intern_wu', '吴实习生', '00', 'intern.wu@example.com', '13810001008', '0', '', '$2a$10$7JB720yubVSZvUI0rEqK/.VqGOZTH.ulu33dHOiBE8ByOhJIrdAu2', '1', '0', '127.0.0.1', '2026-11-20 17:30:00', 'admin', '2026-11-01 09:35:00', 'admin', '2026-11-20 17:30:00', '演示账号：已停用');

INSERT INTO sys_user_role (user_id, role_id)
VALUES
(900001, 2), (900002, 2), (900003, 2), (900004, 2),
(900005, 2), (900006, 2), (900007, 2), (900008, 2);

INSERT INTO sys_user_post (user_id, post_id)
VALUES
(900001, 3), (900002, 3), (900003, 2), (900004, 4),
(900005, 4), (900006, 4), (900007, 4), (900008, 4);

INSERT INTO sys_notice
(notice_id, notice_title, notice_type, notice_content, status, create_by,
 create_time, update_by, update_time, remark)
VALUES
(900001, '冬季长者防跌倒专项提醒', '1', CONVERT('各楼层请加强夜间巡视，重点关注高龄、行动不便及服用降压药后的长者。发现地面湿滑、照明异常请立即报修。' USING utf8mb4), '0', 'admin', '2026-11-25 09:00:00', 'admin', '2026-11-25 09:00:00', '演示公告'),
(900002, '十二月家属开放日活动通知', '1', CONVERT('本月家属开放日定于 12 月 12 日 14:00 举行，包含健康讲座、手工活动和照护沟通会，欢迎家属报名参加。' USING utf8mb4), '0', 'admin', '2026-11-28 10:00:00', 'admin', '2026-11-28 10:00:00', '演示公告'),
(900003, '流感季探访管理要求', '2', CONVERT('近期流感高发，来访人员请配合测温、手消并全程佩戴口罩；有发热、咳嗽等症状者暂缓探访。' USING utf8mb4), '0', 'admin', '2026-12-01 08:30:00', 'admin', '2026-12-01 08:30:00', '演示公告'),
(900004, '护理记录规范培训安排', '1', CONVERT('本周四 15:00 在二楼培训室开展护理记录规范培训，请各楼层护理人员合理安排班次参加。' USING utf8mb4), '0', 'admin', '2026-11-29 14:00:00', 'admin', '2026-11-29 14:00:00', '演示公告'),
(900005, '系统维护通知（已结束）', '2', CONVERT('系统已于 11 月 30 日 01:00-02:00 完成例行维护，当前服务正常。' USING utf8mb4), '1', 'admin', '2026-11-27 16:00:00', 'admin', '2026-11-30 02:10:00', '演示公告');

INSERT INTO sys_job_log
(job_log_id, job_name, job_group, invoke_target, job_message, status,
 exception_info, create_time)
VALUES
(900001, '定时更新合同状态', 'DEFAULT', 'contractJob.updateContractStatusJob', '合同状态更新成功，共处理 2 条', '0', '', '2026-11-28 01:00:00'),
(900002, '定时更新合同状态', 'DEFAULT', 'contractJob.updateContractStatusJob', '合同状态更新成功，共处理 0 条', '0', '', '2026-11-29 01:00:00'),
(900003, '定时更新合同状态', 'DEFAULT', 'contractJob.updateContractStatusJob', '合同状态更新成功，共处理 1 条', '0', '', '2026-11-30 01:00:00'),
(900004, '定时更新合同状态', 'DEFAULT', 'contractJob.updateContractStatusJob', '执行失败：数据库连接超时', '1', 'java.sql.SQLTimeoutException: connection timeout', '2026-12-01 01:00:00'),
(900005, '定时更新合同状态', 'DEFAULT', 'contractJob.updateContractStatusJob', '合同状态更新成功，共处理 1 条', '0', '', '2026-12-02 01:00:00'),
(900006, '系统默认（无参）', 'DEFAULT', 'ryTask.ryNoParams', '执行成功', '0', '', '2026-12-02 08:00:00'),
(900007, '系统默认（有参）', 'DEFAULT', "ryTask.ryParams('ry')", '执行成功', '0', '', '2026-12-02 08:15:00'),
(900008, '系统默认（多参）', 'DEFAULT', "ryTask.ryMultipleParams('ry', true, 2000L, 316.50D, 100)", '执行成功', '0', '', '2026-12-02 08:20:00'),
(900009, '系统默认（无参）', 'DEFAULT', 'ryTask.ryNoParams', '执行成功', '0', '', '2026-12-02 09:00:00'),
(900010, '床位状态巡检', 'DEFAULT', 'bedStatusJob.checkBedStatus', '巡检完成，发现 1 张维修床位', '0', '', '2026-12-02 09:30:00');

INSERT INTO sys_logininfor
(info_id, user_name, ipaddr, login_location, browser, os, status, msg, login_time)
SELECT
    900000 + ROW_NUMBER() OVER (ORDER BY u.n, d.n),
    u.user_name,
    '127.0.0.1',
    '北京市',
    'Chrome 131',
    'Windows 11',
    CASE WHEN MOD(u.n + d.n, 7) = 0 THEN '1' ELSE '0' END,
    CASE WHEN MOD(u.n + d.n, 7) = 0 THEN '密码错误' ELSE '登录成功' END,
    DATE_ADD('2026-11-28 08:00:00', INTERVAL (u.n * 5 + d.n) HOUR)
FROM (
    SELECT 1 AS n, 'admin' AS user_name
    UNION ALL SELECT 2, 'nurse_zhang'
    UNION ALL SELECT 3, 'nurse_li'
    UNION ALL SELECT 4, 'doctor_wang'
    UNION ALL SELECT 5, 'social_chen'
    UNION ALL SELECT 6, 'finance_zhao'
    UNION ALL SELECT 7, 'activity_sun'
    UNION ALL SELECT 8, 'reception_zhou'
    UNION ALL SELECT 9, 'intern_wu'
    UNION ALL SELECT 10, 'admin'
) u
CROSS JOIN (
    SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2
) d;

INSERT INTO sys_oper_log
(oper_id, title, business_type, method, request_method, operator_type, oper_name,
 dept_name, oper_url, oper_ip, oper_location, oper_param, json_result, status,
 error_msg, oper_time, cost_time)
SELECT
    900000 + ROW_NUMBER() OVER (ORDER BY o.n, d.n),
    o.title,
    o.business_type,
    o.method,
    'POST',
    1,
    o.oper_name,
    o.dept_name,
    o.oper_url,
    '127.0.0.1',
    '北京市',
    '{"demo":true}',
    '{"code":200,"msg":"操作成功"}',
    CASE WHEN MOD(o.n + d.n, 11) = 0 THEN 1 ELSE 0 END,
    CASE WHEN MOD(o.n + d.n, 11) = 0 THEN '演示异常日志' ELSE '' END,
    DATE_ADD('2026-11-29 09:00:00', INTERVAL (o.n * 4 + d.n) HOUR),
    35 + MOD(o.n * 7 + d.n, 180)
FROM (
    SELECT 1 AS n, '护理项目' AS title, 1 AS business_type, 'NursingProjectController.add()' AS method, 'admin' AS oper_name, '研发部门' AS dept_name, '/serve/project' AS oper_url
    UNION ALL SELECT 2, '护理计划', 2, 'NursingPlanController.edit()', 'admin', '研发部门', '/serve/plan'
    UNION ALL SELECT 3, '护理等级', 1, 'NursingLevelController.add()', 'admin', '研发部门', '/serve/level'
    UNION ALL SELECT 4, '在院老人', 2, 'ElderInfoController.edit()', 'nurse_zhang', '护理部', '/serve/info'
    UNION ALL SELECT 5, '入住登记', 1, 'CheckInController.apply()', 'reception_zhou', '前台', '/serve/checkIn/apply'
    UNION ALL SELECT 6, '合同管理', 2, 'ContractController.edit()', 'admin', '研发部门', '/serve/contract'
    UNION ALL SELECT 7, '费用账单', 1, 'BillDetailController.add()', 'finance_zhao', '财务部', '/serve/detail'
    UNION ALL SELECT 8, '健康评估', 1, 'HealthAssessmentController.analyzeAsync()', 'doctor_wang', '医务部', '/serve/assessment/analyze-async'
    UNION ALL SELECT 9, '访客预约', 2, 'VisitRecordController.edit()', 'reception_zhou', '前台', '/serve/visitRecord'
    UNION ALL SELECT 10, '用户管理', 2, 'SysUserController.edit()', 'admin', '研发部门', '/system/user'
) o
CROSS JOIN (
    SELECT 0 AS n UNION ALL SELECT 1 UNION ALL SELECT 2
) d;
