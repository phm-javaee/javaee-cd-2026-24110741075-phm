<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    if (session.getAttribute("loginUser") != null) {
        response.sendRedirect(request.getContextPath() + "/activity_list.action");
    } else {
        response.sendRedirect(request.getContextPath() + "/toLogin.action");
    }
%>
