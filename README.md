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
| 依赖管理 | Maven 3.9（`pom.xml`）+ 工程内 `WEB-INF/lib` 托管 jar | 两者版本一一对应：Maven 用于命令行构建 WAR，`WEB-INF/lib` 供 Eclipse 直接发布 |
| 版本管理 | Git 2.56 + GitHub（`phm-javaee`） | 源码托管于 GitHub 私有/公开仓库 |

## 三、目录结构

```
ClubSign/
├── README.md                     # 项目说明（本文件）
├── AI_LOG.md                     # AI 协作记录（时间、工具、目的、要点、产出、采纳情况）
├── .gitignore                    # 忽略编译产物、IDE 配置、本地配置与密钥
├── pom.xml                       # Maven 构建描述（war 打包、依赖版本、JDK 1.8）
├── env.bat                       # 项目级环境变量（JAVA_HOME / CATALINA_HOME / PATH 等）
├── build.bat                     # 一键 Maven 构建 → target/ClubSign.war
├── deploy.bat                    # 一键部署 WAR 到 Tomcat 9 并重启、探活
├── db-init.bat                   # 一键执行 db/clubsign.sql 初始化数据库
├── check-env.ps1                 # 环境自检（JDK / Maven / MySQL / Tomcat / Git / GitHub）
├── start-tomcat.bat              # 启动 Tomcat 9（调用 env.bat）
├── stop-tomcat.bat               # 停止 Tomcat 9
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
│   ├── 测试/
│   │   ├── 测试用例集.md          # 主要业务路径与异常路径用例
│   │   ├── 测试报告.md            # 测试结论与覆盖率说明
│   │   └── 缺陷登记与回归记录.md   # 缺陷登记、处理与回归结果
│   └── 答辩/
│       └── ClubSign课程设计答辩PPT.pptx  # 课程设计答辩演示文稿（含讲稿备注）
└── src/
    ├── main/
    │   ├── java/com/clubsign/    # action / service / dao / entity / interceptor / util / exception
    │   └── webapp/
    │       ├── index.jsp                  # 入口跳转页
    │       ├── static/css/app.css         # 全局样式
    │       └── WEB-INF/
    │           ├── web.xml                # Struts2 过滤器与会话配置
    │           ├── lib/                   # 第三方依赖 jar（与 pom.xml 版本一致）
    │           └── jsp/
    │               ├── login.jsp          # 登录页
    │               ├── error.jsp          # 全局错误页
    │               ├── common/            # header.jsp / footer.jsp 公共片段
    │               ├── activity/          # list / detail / form / participants 活动页面
    │               ├── registration/      # my.jsp 我的报名
    │               ├── checkin/           # list.jsp 签到记录
    │               └── stat/              # index.jsp 管理员统计 / mine.jsp 个人统计
```

## 四、开发环境（JDK / Maven / MySQL / Tomcat / Git）

### 1. 组件与版本要求

| 组件 | 版本要求 | 目录 / 配置方式 | 用途 |
| --- | --- | --- | --- |
| JDK | 1.8（必须） | 安装目录由环境变量 `CLUBSIGN_JDK` 指定（`env.bat` 内置默认示例路径，他机按实际修改） | 编译与运行；Struts2 2.5 与 Tomcat 9 均要求 Java 8 |
| Maven | 3.6+ | 目录由 `CLUBSIGN_MAVEN` 指定 | 命令行构建 WAR（`mvn clean package`） |
| MySQL | 8.0 | 安装目录由 `CLUBSIGN_MYSQL` 指定；Windows 服务名 `MySQL80` | 数据库服务 |
| Tomcat | 9.0（Servlet 3.1 / `javax.*`） | 目录由 `CLUBSIGN_TOMCAT` 指定 | Web 容器；**不可用 Tomcat 10**（`jakarta.*` 包名不兼容） |
| Git | 2.40+ | 目录由 `CLUBSIGN_GIT` 指定 | 版本管理与 GitHub 推送 |

> 说明：`env.bat` 顶部的 `CLUBSIGN_*` 路径仅为本机默认示例，换机器时按实际安装目录修改，或在系统环境变量中覆盖对应 `CLUBSIGN_*`，无需改动系统 `JAVA_HOME`。注意：JDK 24 无法用 `-source 1.8` 稳定编译本项目，构建与运行请通过 `env.bat` 将 `JAVA_HOME` 指向 JDK 8，且只影响当前命令行窗口。

### 2. 环境变量统一入口：`env.bat`

```bat
cd /d D:\eclipse-workspace\ClubSign
call env.bat
```

执行后当前窗口内 `java`、`javac`、`mvn`、`mysql`、`git`、`catalina` 均可直接使用，并输出如下自检信息：

```
[env] JAVA_HOME     = D:\Java\jdk1.8.0_504  (javac 1.8.0_504)
[env] CATALINA_HOME = D:\apache-tomcat-9.0.121
[env] M2_HOME       = D:\apache-maven-3.9.16
[env] MYSQL_HOME    = C:\Program Files\MySQL\MySQL Server 8.0
[env] GIT           = C:\Program Files\Git
```

换机器时只改 `env.bat` 顶部 5 个 `CLUBSIGN_*` 路径即可，无需改动系统环境变量。

### 3. 一键脚本

| 脚本 | 作用 | 前置条件 |
| --- | --- | --- |
| `db-init.bat` | 执行 `db/clubsign.sql`，重建 `clubsign` 库并写入演示数据 | MySQL80 服务已启动 |
| `build.bat` | `mvn clean package`，产物 `target/ClubSign.war` | 无需额外配置，内部自动 `call env.bat` |
| `deploy.bat` | 停止 Tomcat → 清理旧部署 → 复制 WAR → 启动 → 探活 `toLogin.action` | 已执行 `build.bat` |
| `start-tomcat.bat` | 仅启动 Tomcat 9 并等待就绪 | — |
| `stop-tomcat.bat` | 停止 Tomcat 9 | — |
| `check-env.ps1` | 逐项自检 JDK / Maven / MySQL / Tomcat / Git / GitHub 连通性与远端可读 | — |

环境自检命令：

```powershell
powershell -ExecutionPolicy Bypass -File .\check-env.ps1
```

预期 7 项全部“通过”（JDK 1.8、Maven、MySQL 8、Tomcat 9、Git、访问 github.com、GitHub 远端读取）。

### 4. Maven 与 IDE 的双轨关系

- **Maven**：`pom.xml` 声明与 `WEB-INF/lib` 完全同版本的依赖（struts2-core 2.5.33、ognl 3.1.29、freemarker 2.3.31、javassist 3.20.0-GA、commons-fileupload 1.4、commons-io 2.6、commons-lang3 3.8.1、protobuf-java 3.21.9、log4j 2.20.0、mysql-connector-j 8.0.33），`javax.servlet-api 3.1.0` 为 `provided`；`struts.xml`、`log4j2.xml`、`db.properties` 由 `src/main/java` 复制进 `WEB-INF/classes`。
- **Eclipse**：原有 `.classpath`／`.project` 与 `WEB-INF/lib` 保持不变，仍可直接 `Run on Server` 发布到 Tomcat 9，两种方式互不干扰。
- `target/`、`build/` 均在 `.gitignore` 中，构建产物不入库。

### 5. GitHub 访问与推送

```bat
call env.bat
git remote -v                      # origin = https://github.com/phm-javaee/javaee-cd-2026-24110741075-phm.git
git ls-remote --heads origin       # 验证能够读取远端（无需凭据，公开仓库即可）
git add -A && git commit -m "..."  # 本地提交
git push origin main               # 推送需 GitHub 账号凭据（HTTPS Token 或 SSH Key）
```

- 凭据配置二选一：HTTPS 使用 Personal Access Token（`git config --global credential.helper manager` 由 Git Credential Manager 保存）；或使用 SSH（`ssh-keygen` 后把公钥加到 GitHub 账号）。
- 若 `git ls-remote` 失败，先排查网络/代理（`check-env.ps1` 会同时检测 `https://github.com` 是否可达）。

## 五、数据库初始化

1. 启动 MySQL 8.x（本机为 Windows 服务 `MySQL80`），确认账号具备建库权限。
2. 执行脚本（脚本会自动创建数据库 `clubsign` 并写入演示数据），**推荐直接双击 `db-init.bat`**，或手动执行：

   ```bash
   mysql -uroot -p < db/clubsign.sql
   ```

3. 脚本默认字符集 `utf8mb4`，排序规则 `utf8mb4_general_ci`，存储引擎 InnoDB。
4. 演示数据包含 1 个管理员、3 个学生、5 个社团、8 个活动（含 2 个报名满员活动）、15 条报名记录、7 条签到记录（覆盖近期至 9 天前等不同时间段）。

## 六、本地运行步骤（他机复现）

### 1. 环境准备

按“四、开发环境”逐项安装 JDK 1.8 / Maven / MySQL 8 / Tomcat 9 / Git，并修改 `env.bat` 中的 5 个 `CLUBSIGN_*` 路径；执行 `check-env.ps1` 确认全部通过。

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

**方式 B：Maven 构建 + 脚本部署（推荐，命令行可复现）**

1. 双击 `db-init.bat` 初始化数据库；
2. 双击 `build.bat`，生成 `target/ClubSign.war`；
3. 双击 `deploy.bat`，自动部署到 Tomcat 9 并重启、探活；
4. 浏览器访问 `http://localhost:8080/ClubSign/`。

**方式 C：Eclipse 内 Tomcat 启动**

按方式 A 导入工程后直接 `Run on Server`；Tomcat 9 需指向 `D:\apache-tomcat-9.0.121`（或 `env.bat` 中的路径），JRE 选择 JavaSE-1.8。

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

## 七、主要功能一览

- **活动管理（管理员）**：活动新增、编辑、发布、结束、删除；按关键词/状态检索；查看报名名单。
- **报名（学生）**：浏览活动、在线报名、取消报名、查看我的报名记录。
- **签到**：学生在签到时间窗内自助签到；管理员在报名名单中代签、撤销签到；查看全部签到记录。
- **统计**：管理员总览（活动数、报名数、签到数、签到率）、活动维度统计、社团维度统计；学生个人报名/签到/即将参加统计。

## 八、分支与提交规范

### 1. 分支模型

| 分支 | 定位 | 合入方向 |
| --- | --- | --- |
| `main` | 可运行主干，始终保持可部署 | 由 `dev` 验收后合入 |
| `dev` | 集成分支，汇总各功能改动 | 各 `feature/*` 完成后合入 |
| `feature/功能名` | 功能分支，从 `dev` 拉出 | 通过 Pull Request 合入 `dev` |

### 2. 提交信息格式

提交信息统一采用 `类型(范围): 说明`，类型仅限下表：

| 类型 | 含义 |
| --- | --- |
| `feat` | 新功能或新模块 |
| `fix` | 缺陷修复 |
| `refactor` | 不改变行为的重构 |
| `docs` | 文档增改 |
| `test` | 测试用例或测试脚本 |
| `chore` | 构建、配置、依赖、脚本等杂项 |

说明部分写清“做了什么、为什么做”，不写模糊的“更新代码”。

### 3. 提交节奏

- 单次提交聚焦一件事，不把多项工作压成一次提交；
- 按功能 / 模块 / 文档拆分提交，便于审阅与回溯；
- 本仓库提交均按上述类型与格式标注，提交范围与对应改动见 `AI_LOG.md`。

## 九、AI 工具使用声明

本项目在课程设计过程中使用了 AI 编程助手（豆包 / 大模型对话）作为辅助工具，使用范围包括：

- 协助梳理 Struts2 工程分层结构与 Action/Service/DAO 职责划分；
- 协助生成数据库表结构、SQL 语句与基础代码骨架；
- 协助撰写需求、设计、测试等课程文档初稿；
- 对报错信息进行定位思路提示与代码复查建议。

**声明**：所有业务规则、字段设计、功能取舍均由本人确定；生成的代码与文档均经本人在本机 JDK 8 + Tomcat 9 + MySQL 8 环境中编译、运行并调试通过；仓库中不存在直接复制粘贴且未理解的代码。AI 协作的具体时间、工具、提示要点与采纳情况详见 `AI_LOG.md`。