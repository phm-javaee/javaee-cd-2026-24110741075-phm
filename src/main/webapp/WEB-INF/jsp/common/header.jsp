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
    String uri = request.getRequestURI();
    String active = null;
    if (uri.contains("/activity_list"))         active = "activity_list";
    else if (uri.contains("/registration_my"))   active = "registration_my";
    else if (uri.contains("/checkin_"))          active = "checkin_list";
    else if (uri.contains("/stat_index"))        active = "stat_index";
    else if (uri.contains("/stat_mine"))         active = "stat_mine";
    else if (uri.contains("/activity_"))         active = "activity_list";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
    <title>校园社团活动平台</title>
    <link rel="stylesheet" href="<%= ctx %>/static/css/app.css"/>
</head>
<body>
<header class="topbar">
    <div class="topbar-inner">
        <a class="brand" href="<%= ctx %>/activity_list.action">
            <span class="brand-mark">社</span>
            <span class="brand-text">
                <strong>校园社团活动平台</strong>
                <small>Club Activity Platform</small>
            </span>
        </a>
        <nav class="nav">
            <s:if test="#session.loginUser.role == 'ADMIN'">
                <a class="<%= "activity_list".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/activity_list.action">活动管理</a>
                <a href="<%= ctx %>/activity_add.action">新建活动</a>
                <a class="<%= "checkin_list".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/checkin_list.action">签到记录</a>
                <a class="<%= "stat_index".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/stat_index.action">统计中心</a>
            </s:if>
            <s:else>
                <a class="<%= "activity_list".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/activity_list.action">活动广场</a>
                <a class="<%= "registration_my".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/registration_my.action">我的报名</a>
                <a class="<%= "stat_mine".equals(active) ? "nav-active" : "" %>" href="<%= ctx %>/stat_mine.action">我的统计</a>
            </s:else>
        </nav>
        <div class="user-box">
            <span class="avatar"><s:property value="#session.loginUser.realName.substring(0,1)"/></span>
            <div class="user-meta">
                <strong><s:property value="#session.loginUser.realName"/></strong>
                <small>@<s:property value="#session.loginUser.username"/></small>
            </div>
            <span class="role-pill"><s:property value="#session.loginUser.roleText"/></span>
            <a class="logout-link" href="<%= ctx %>/logout.action">退出登录</a>
        </div>
    </div>
</header>
<div class="page">
    <% if (flashMessage != null) { %>
    <div class="alert <%= "error".equals(flashType) ? "alert-error" : "alert-success" %>"><%= flashMessage %></div>
    <% } %>
    <s:if test="hasActionErrors()">
        <div class="alert alert-error"><s:actionerror/></div>
    </s:if>
