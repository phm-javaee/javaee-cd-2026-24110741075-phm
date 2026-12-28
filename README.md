# 校园社团活动报名与签到系统（ClubSign）

## 一、题目与抽题编号

| 项目 | 内容 |
| --- | --- |
| 课程设计题目 | 校园社团活动报名与签到系统：活动 / 报名 / 签到 / 统计 |
| 抽题编号（学号） | 24110741075 |
| GitHub 账号 | phm-javaee |
| 仓库地址 | https://github.com/phm-javaee/javaee-cd-2026-24110741075-phm |
| 部署上下文路径 | `/ClubSign` |

系统面向高校社团管理场景，覆盖**活动发布与管理、学生在线报名、现场自助/管理员代签、报名与签到数据统计**四条业务主线，分为管理员（ADMIN）与学生（STUDENT）两类角色。

## 二、技术栈

| 层次 | 技术 / 版本 | 说明 |
| --- | --- | --- |
| 运行环境 | JDK 1.8、Apache Tomcat 9.0、Servlet 3.0 | Eclipse 动态 Web 工程 |
| Web 框架 | Struts 2.5.33 | 基于 `StrutsPrepareAndExecuteFilter` 拦截 `*.action` |
| 持久层 | JDBC（`PreparedStatement`，原生手写 DAO） | 未使用 ORM 框架 |
| 数据库 | MySQL 8.x，字符集 utf8mb4 | 驱动 `mysql-connector-j 8.0.33` |
| 视图层 | JSP + Struts2 标签 + 原生 CSS | 无前端框架 |
| 日志 | Log4j 2.20.0（控制台输出） | — |
| 依赖管理 | 工程内 `WEB-INF/lib` 托管第三方 jar | 未使用 Maven |

## 三、目录结构

```
ClubSign/
├── README.md                     # 项目说明（本文件）
├── AI_LOG.md                     # AI 协作记录（时间、工具、目的、要点、产出、采纳情况）
├── .gitignore                    # 忽略编译产物、IDE 配置、本地配置与密钥
├── db/
│   ├── clubsign.sql              # 建库建表 + 初始化演示数据脚本
│   └── db.properties.example     # 数据源配置示例（不含真实密码）
├── docs/
│   ├── 需求/
│   │   └── 需求规格说明书.md      # 用例图、用例描述、功能/非功能清单、验收标准
│   ├── 设计/
│   │   ├── 架构设计说明书.md      # 分层图、模块图、部署图、ADR
│   │   ├── 数据库设计说明书.md    # ER 图、表结构、字段与约束说明
│   │   └── 接口清单.md            # Action、URL、入参、权限与返回结果
│   └── 测试/
│       ├── 测试用例集.md          # 主要业务路径与异常路径用例
│       ├── 测试报告.md            # 测试结论与覆盖率说明
│       └── 缺陷登记与回归记录.md   # 缺陷登记、处理与回归结果
└── src/
    ├── main/
    │   ├── java/com/clubsign/    # action / service / dao / entity / interceptor / util / exception
    │   └── webapp/               # JSP 页面、静态资源、WEB-INF/lib 依赖 jar
```

## 四、数据库初始化

1. 启动 MySQL 8.x，确认账号具备建库权限。
2. 执行脚本（脚本会自动创建数据库 `clubsign` 并写入演示数据）：

   ```bash
   mysql -uroot -p < db/clubsign.sql
   ```

3. 脚本默认字符集 `utf8mb4`，排序规则 `utf8mb4_general_ci`，存储引擎 InnoDB。
4. 演示数据包含 1 个管理员、3 个学生、5 个社团、6 个活动、10 条报名记录、4 条签到记录。

## 五、本地运行步骤（他机复现）

### 1. 环境准备

- JDK 1.8（`JAVA_HOME` 指向 JDK 8）
- Tomcat 9.0（`CATALINA_HOME` 指向 Tomcat 9）
- MySQL 8.x 已启动并可连接

### 2. 配置数据源

复制数据源示例文件，按本机数据库账号密码修改：

```bash
# Windows PowerShell
Copy-Item db/db.properties.example src/main/java/db.properties
```

编辑 `src/main/java/db.properties`：

```properties
jdbc.driver=com.mysql.cj.jdbc.Driver
jdbc.url=jdbc:mysql://localhost:3306/clubsign?useUnicode=true&characterEncoding=utf8&useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Shanghai
jdbc.username=root
jdbc.password=你的数据库密码
```

> `db.properties` 含本地数据库密码，已被 `.gitignore` 排除，不会进入仓库。

### 3. 部署运行

**方式 A：Eclipse 导入**

1. Eclipse 中 `Import → Existing Projects into Workspace`，选择本目录；
2. 目标运行时选择 Apache Tomcat v9.0，JDK 选择 JavaSE-1.8；
3. 将工程发布到 Tomcat 9，启动服务器。

**方式 B：脚本启动**

按需修改 `start-tomcat.bat` 中的 `JAVA_HOME`、`CATALINA_HOME` 后双击运行。

### 4. 访问系统

浏览器打开：

```
http://localhost:8080/ClubSign/
```

未登录会自动跳转到登录页。

### 5. 演示账号

| 角色 | 用户名 | 密码 | 说明 |
| --- | --- | --- | --- |
| 管理员 | admin | admin123 | 活动管理、报名名单、代签/撤销、统计总览 |
| 学生 | student1 | 123456 | 报名、取消报名、自助签到、个人统计 |
| 学生 | student2 | 123456 | 同上，活动 2 进行中可自助签到 |
| 学生 | student3 | 123456 | 同上 |

## 六、主要功能一览

- **活动管理（管理员）**：活动新增、编辑、发布、结束、删除；按关键词/状态检索；查看报名名单。
- **报名（学生）**：浏览活动、在线报名、取消报名、查看我的报名记录。
- **签到**：学生在签到时间窗内自助签到；管理员在报名名单中代签、撤销签到；查看全部签到记录。
- **统计**：管理员总览（活动数、报名数、签到数、签到率）、活动维度统计、社团维度统计；学生个人报名/签到/即将参加统计。

## 七、AI 工具使用声明

本项目在课程设计过程中使用了 AI 编程助手（豆包 / 大模型对话）作为辅助工具，使用范围包括：

- 协助梳理 Struts2 工程分层结构与 Action/Service/DAO 职责划分；
- 协助生成数据库表结构、SQL 语句与基础代码骨架；
- 协助撰写需求、设计、测试等课程文档初稿；
- 对报错信息进行定位思路提示与代码复查建议。

**声明**：所有业务规则、字段设计、功能取舍均由本人确定；生成的代码与文档均经本人在本机 JDK 8 + Tomcat 9 + MySQL 8 环境中编译、运行并调试通过；仓库中不存在直接复制粘贴且未理解的代码。AI 协作的具体时间、工具、提示要点与采纳情况详见 `AI_LOG.md`。
