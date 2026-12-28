<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="s" uri="/struts-tags" %>
<%
    String flashMessage = (String) session.getAttribute("flash");
    String flashType = (String) session.getAttribute("flashType");
    if (flashMessage != null) {
        session.removeAttribute("flash");
        session.removeAttribute("flashType");
    }
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>登录 · 校园社团活动平台</title>
    <link rel="stylesheet" href="<%= ctx %>/static/css/app.css"/>
</head>
<body class="login-page">
<div class="login-shell">
    <div class="login-brand">
        <div class="brand-mark">社</div>
        <h1>校园社团活动平台</h1>
        <p>活动发布 · 在线报名 · 现场签到 · 数据统计</p>
    </div>

    <div class="login-card">
        <h2>账号登录</h2>
        <p class="login-subtitle">请使用学号账号或管理员账号登录系统</p>

        <% if (flashMessage != null) { %>
        <div class="alert <%= "error".equals(flashType) ? "alert-error" : "alert-success" %>"><%= flashMessage %></div>
        <% } %>
        <s:if test="hasActionErrors()">
            <div class="alert alert-error"><s:actionerror/></div>
        </s:if>

        <form action="<%= ctx %>/doLogin.action" method="post" autocomplete="off">
            <label for="username">用户名</label>
            <input class="input" type="text" id="username" name="username"
                   value="<s:property value='username'/>" placeholder="请输入用户名" required/>

            <label for="password">密码</label>
            <input class="input" type="password" id="password" name="password"
                   placeholder="请输入密码" required/>

            <button type="submit" class="btn btn-primary btn-block">登 录</button>
        </form>

        <div class="demo-accounts">
            <strong>演示账号</strong>
            <div class="demo-list">
                <span class="demo-item">admin / admin123（管理员）</span>
                <span class="demo-item">student1 / 123456（学生）</span>
            </div>
        </div>
    </div>

    <div class="login-foot">校园社团活动报名与签到系统 · JavaEE 课程设计</div>
</div>
</body>
</html>
