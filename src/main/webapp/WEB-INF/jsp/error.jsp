<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>操作未完成</h1>
        <p class="subtitle">请检查操作内容，或返回列表重试</p>
    </div>
</div>

<div class="card">
    <div class="card-body">
        <div class="alert alert-error">
            <s:if test="exception != null">
                <s:property value="exception.message"/>
            </s:if>
            <s:else>
                请求处理失败，请稍后重试。
            </s:else>
        </div>
        <p class="form-hint">
            如果问题持续出现，请确认数据库连接配置（WEB-INF/classes/db.properties）是否正确。
        </p>
        <div class="form-actions">
            <a class="btn btn-primary" href="<%= request.getContextPath() %>/activity_list.action">返回活动列表</a>
            <a class="btn btn-ghost" href="<%= request.getContextPath() %>/toLogin.action">返回登录页</a>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
