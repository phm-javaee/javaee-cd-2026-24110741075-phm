<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>我的统计</h1>
        <p class="subtitle">查看个人参与活动、签到情况与签到率</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-outline" href="<%= ctx %>/registration_my.action">我的报名</a>
        <a class="btn btn-ghost" href="<%= ctx %>/activity_list.action">活动广场</a>
    </div>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">累计报名</div>
        <div class="stat-value"><s:property value="mineStat.regCount"/><small>个活动</small></div>
        <div class="stat-hint">包含已取消以外的有效报名</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">已签到</div>
        <div class="stat-value green"><s:property value="mineStat.checkinCount"/><small>次</small></div>
        <div class="stat-hint">自助签到与管理员代签合计</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">待参加</div>
        <div class="stat-value orange"><s:property value="mineStat.upcomingCount"/><small>个</small></div>
        <div class="stat-hint">已报名且尚未开始的活动</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">个人签到率</div>
        <div class="stat-value"><s:property value="mineStat.attendanceRate"/><small>%</small></div>
        <div class="stat-hint">已签到 / 累计报名</div>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">参与明细</div>
            <div class="card-subtitle">你在全部活动中的报名与签到状态</div>
        </div>
    </div>
    <s:if test="registrations.isEmpty()">
        <div class="empty">
            <div class="empty-mark">空</div>
            <p>还没有参与记录，去活动广场看看吧</p>
            <a class="btn btn-primary" href="<%= ctx %>/activity_list.action">浏览活动</a>
        </div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th>活动</th>
                    <th>活动时间</th>
                    <th>报名状态</th>
                    <th>签到状态</th>
                    <th>签到时间</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="registrations" var="r">
                    <tr>
                        <td class="title-cell"><s:property value="#r.activityTitle"/></td>
                        <td class="no-wrap"><s:date name="#r.startTime" format="MM月dd日 HH:mm"/></td>
                        <td>
                            <s:if test="#r.status == 1"><span class="badge badge-success">已报名</span></s:if>
                            <s:else><span class="badge badge-muted">已取消</span></s:else>
                        </td>
                        <td>
                            <s:if test="#r.checkedIn"><span class="badge badge-success">已签到</span></s:if>
                            <s:else><span class="badge badge-warning">未签到</span></s:else>
                        </td>
                        <td class="no-wrap">
                            <s:if test="#r.checkedIn"><s:date name="#r.checkinTime" format="MM月dd日 HH:mm"/></s:if>
                            <s:else><span class="muted">-</span></s:else>
                        </td>
                    </tr>
                </s:iterator>
                </tbody>
            </table>
        </div>
    </s:else>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
