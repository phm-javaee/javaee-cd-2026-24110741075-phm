-- ============================================================
-- 校园社团活动报名与签到系统  数据库初始化脚本
-- 环境：MySQL 8.x / 字符集 utf8mb4
-- 使用方式：mysql -uroot -p < db/clubsign.sql
-- ============================================================

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS clubsign
  DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

USE clubsign;

DROP TABLE IF EXISTS cs_checkin;
DROP TABLE IF EXISTS cs_registration;
DROP TABLE IF EXISTS cs_activity;
DROP TABLE IF EXISTS cs_club;
DROP TABLE IF EXISTS cs_user;

-- ------------------------------------------------------------
-- 用户表：role = ADMIN(管理员) / STUDENT(学生)
-- ------------------------------------------------------------
CREATE TABLE cs_user (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  username    VARCHAR(50)  NOT NULL UNIQUE,
  password    VARCHAR(100) NOT NULL,
  real_name   VARCHAR(50)  NOT NULL,
  role        VARCHAR(20)  NOT NULL DEFAULT 'STUDENT',
  phone       VARCHAR(20),
  create_time DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 社团表
-- ------------------------------------------------------------
CREATE TABLE cs_club (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  name        VARCHAR(80)  NOT NULL,
  leader      VARCHAR(50),
  description VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 活动表：status 活动状态枚举
--   0 = 草稿（未发布，学生不可见）
--   1 = 已发布（开放报名 / 进行中）
--   2 = 已结束（活动已结束，停止报名与签到）
-- ------------------------------------------------------------
CREATE TABLE cs_activity (
  id               INT PRIMARY KEY AUTO_INCREMENT,
  title            VARCHAR(100) NOT NULL,
  club_id          INT          NOT NULL,
  location         VARCHAR(100) NOT NULL,
  start_time       DATETIME     NOT NULL,
  end_time         DATETIME     NOT NULL,
  sign_deadline    DATETIME     NOT NULL,
  max_participants INT          NOT NULL DEFAULT 50,
  status           TINYINT      NOT NULL DEFAULT 0 COMMENT '活动状态：0 草稿 / 1 已发布 / 2 已结束',
  description      TEXT,
  create_time      DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_activity_club FOREIGN KEY (club_id) REFERENCES cs_club (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='校园社团活动表';

-- ------------------------------------------------------------
-- 报名表：status = 1有效 / 0已取消；(activity_id, user_id) 唯一
-- ------------------------------------------------------------
CREATE TABLE cs_registration (
  id          INT PRIMARY KEY AUTO_INCREMENT,
  activity_id INT          NOT NULL,
  user_id     INT          NOT NULL,
  reg_time    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  status      TINYINT      NOT NULL DEFAULT 1,
  remark      VARCHAR(100),
  UNIQUE KEY uk_activity_user (activity_id, user_id),
  CONSTRAINT fk_reg_activity FOREIGN KEY (activity_id) REFERENCES cs_activity (id),
  CONSTRAINT fk_reg_user     FOREIGN KEY (user_id)     REFERENCES cs_user (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ------------------------------------------------------------
-- 签到表：一条报名记录最多一条签到
-- checkin_type = SELF(学生自助) / ADMIN(管理员代签)
-- ------------------------------------------------------------
CREATE TABLE cs_checkin (
  id             INT PRIMARY KEY AUTO_INCREMENT,
  registration_id INT         NOT NULL UNIQUE,
  checkin_time   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  checkin_type   VARCHAR(20)   NOT NULL DEFAULT 'SELF',
  operator_id    INT,
  CONSTRAINT fk_checkin_reg FOREIGN KEY (registration_id) REFERENCES cs_registration (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ============================================================
-- 演示数据
-- ============================================================

INSERT INTO cs_user (id, username, password, real_name, role, phone) VALUES
  (1, 'admin',    'admin123', '系统管理员', 'ADMIN',   '13800000001'),
  (2, 'student1', '123456',   '张小明',     'STUDENT', '13800000002'),
  (3, 'student2', '123456',   '李小红',     'STUDENT', '13800000003'),
  (4, 'student3', '123456',   '王大力',     'STUDENT', '13800000004');

INSERT INTO cs_club (id, name, leader, description) VALUES
  (1, '音乐社',       '陈老师', '热爱音乐，用歌声点亮校园生活'),
  (2, '篮球社',       '赵教练', '挥洒汗水，享受篮球带来的快乐'),
  (3, '计算机协会',   '刘老师', '编程、算法与前沿技术交流'),
  (4, '青年志愿者协会', '孙老师', '奉献爱心，服务校园与社会'),
  (5, '摄影社',       '周老师', '用镜头记录校园最美的瞬间');

INSERT INTO cs_activity
  (id, title, club_id, location, start_time, end_time, sign_deadline,
   max_participants, status, description) VALUES
  (1, '校园十佳歌手大赛', 1, '大学生活动中心', 
      DATE_ADD(NOW(), INTERVAL 5 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 5 DAY), INTERVAL 3 HOUR),
      DATE_ADD(NOW(), INTERVAL 3 DAY), 100, 1,
      '一年一度的校园音乐盛事，面向全校学生开放报名。比赛分为初赛与决赛两个阶段，欢迎热爱唱歌的同学踊跃参加，展现青春风采。'),
  (2, '春季篮球友谊赛', 2, '东区篮球场',
      DATE_SUB(NOW(), INTERVAL 1 HOUR), DATE_ADD(NOW(), INTERVAL 2 HOUR),
      DATE_SUB(NOW(), INTERVAL 1 DAY), 30, 1,
      '以球会友，增进交流。比赛采用五人制，现场签到后统一分组，请提前十分钟到场热身。'),
  (3, '48小时编程马拉松', 3, '实验楼 A305',
      DATE_ADD(NOW(), INTERVAL 10 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 10 DAY), INTERVAL 1 DAY),
      DATE_ADD(NOW(), INTERVAL 7 DAY), 40, 1,
      '围绕校园生活场景进行创意开发，组队完成作品并现场答辩。提供场地与网络，欢迎各专业同学报名挑战。'),
  (4, '社区环保志愿行动', 4, '学校南门集合',
      DATE_SUB(NOW(), INTERVAL 10 DAY), DATE_ADD(DATE_SUB(NOW(), INTERVAL 10 DAY), INTERVAL 4 HOUR),
      DATE_SUB(NOW(), INTERVAL 12 DAY), 50, 2,
      '前往周边社区开展垃圾分类宣传与环境清洁志愿服务，活动结束后统一录入志愿时长。'),
  (5, '校园摄影采风', 5, '老校区梧桐大道',
      DATE_ADD(NOW(), INTERVAL 14 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 14 DAY), INTERVAL 3 HOUR),
      DATE_ADD(NOW(), INTERVAL 10 DAY), 20, 1,
      '由摄影社骨干带队，讲解人像与风光拍摄技巧，现场实践并交流作品，请自备相机或手机。'),
  (6, '社团迎新晚会（筹备中）', 1, '待定',
      DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 20 DAY), INTERVAL 3 HOUR),
      DATE_ADD(NOW(), INTERVAL 15 DAY), 200, 0,
      '面向新生的社团风采展示晚会，目前处于筹备阶段，暂未对外开放报名。'),
  (7, '算法集训营', 3, '实验楼 B201',
      DATE_ADD(NOW(), INTERVAL 20 DAY), DATE_ADD(DATE_ADD(NOW(), INTERVAL 20 DAY), INTERVAL 1 DAY),
      DATE_ADD(NOW(), INTERVAL 15 DAY), 3, 1,
      '面向计算机协会会员的算法集训与组队训练，名额有限，报满即止（用于满员报名统计场景）。'),
  (8, '新生篮球教学赛', 2, '西区篮球场',
      DATE_SUB(NOW(), INTERVAL 6 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY),
      DATE_SUB(NOW(), INTERVAL 7 DAY), 2, 2,
      '面向新生的篮球基础教学与友谊赛，已结束，签到记录用于不同时间段统计场景。');

INSERT INTO cs_registration (id, activity_id, user_id, reg_time, status, remark) VALUES
  (1, 1, 2, DATE_SUB(NOW(), INTERVAL 1 DAY),  1, NULL),
  (2, 1, 3, DATE_SUB(NOW(), INTERVAL 20 HOUR), 1, NULL),
  (3, 1, 4, DATE_SUB(NOW(), INTERVAL 2 HOUR),  1, NULL),
  (4, 2, 2, DATE_SUB(NOW(), INTERVAL 3 DAY),   1, '准时到场'),
  (5, 2, 3, DATE_SUB(NOW(), INTERVAL 2 DAY),   1, NULL),
  (6, 3, 3, DATE_SUB(NOW(), INTERVAL 5 HOUR),  1, NULL),
  (7, 4, 2, DATE_SUB(NOW(), INTERVAL 13 DAY),  1, NULL),
  (8, 4, 3, DATE_SUB(NOW(), INTERVAL 12 DAY),  1, NULL),
  (9, 4, 4, DATE_SUB(NOW(), INTERVAL 11 DAY),  1, NULL),
  (10, 5, 2, DATE_SUB(NOW(), INTERVAL 1 DAY),  0, '临时有事，已取消'),
  (11, 7, 2, DATE_SUB(NOW(), INTERVAL 2 DAY),   1, NULL),
  (12, 7, 3, DATE_SUB(NOW(), INTERVAL 1 DAY),   1, NULL),
  (13, 7, 4, DATE_SUB(NOW(), INTERVAL 20 HOUR), 1, NULL),
  (14, 8, 3, DATE_SUB(NOW(), INTERVAL 8 DAY),  1, NULL),
  (15, 8, 4, DATE_SUB(NOW(), INTERVAL 8 DAY),  1, NULL);

INSERT INTO cs_checkin (id, registration_id, checkin_time, checkin_type, operator_id) VALUES
  (1, 4, DATE_SUB(NOW(), INTERVAL 45 MINUTE), 'SELF', NULL),
  (2, 7, DATE_SUB(NOW(), INTERVAL 9 DAY),      'ADMIN', 1),
  (3, 8, DATE_SUB(NOW(), INTERVAL 9 DAY),      'ADMIN', 1),
  (4, 9, DATE_SUB(NOW(), INTERVAL 9 DAY),      'ADMIN', 1),
  (5, 5, DATE_SUB(NOW(), INTERVAL 1 DAY),       'SELF', NULL),
  (6, 14, DATE_SUB(NOW(), INTERVAL 5 DAY),      'ADMIN', 1),
  (7, 15, DATE_SUB(NOW(), INTERVAL 6 DAY),      'ADMIN', 1);

-- 说明：
-- 账号 admin / admin123（管理员）
-- 账号 student1、student2、student3 / 123456（学生）
-- 活动 2 正在进行中，可用 student2 自助签到，也可用管理员在报名名单中代签。
-- 活动 7（算法集训营）、活动 8（新生篮球教学赛）报名人数均已达到上限，用于满员报名统计场景；
-- 签到记录分布在 45 分钟前、1 天前、5 天前、6 天前、9 天前等不同时间段，用于统计时间分布核对。
