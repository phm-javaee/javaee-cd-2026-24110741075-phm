<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>社团统计</h1>
        <p class="subtitle">查看指定社团的活动数量、累计报名与签到情况</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-ghost" href="<%= ctx %>/stat_index.action">返回统计中心</a>
    </div>
</div>

<s:if test="clubStat.clubName == null">
    <div class="card">
        <div class="empty"><p>未找到编号为 <s:property value="clubId"/> 的社团，或该社团暂无统计数据。</p></div>
    </div>
</s:if>
<s:else>
    <div class="stat-grid">
        <div class="stat-card">
            <div class="stat-label">社团名称</div>
            <div class="stat-value"><s:property value="clubStat.clubName"/></div>
            <div class="stat-hint">社团编号 <s:property value="clubStat.clubId"/></div>
        </div>
        <div class="stat-card">
            <div class="stat-label">活动数量</div>
            <div class="stat-value"><s:property value="clubStat.activityCount"/><small>个</small></div>
            <div class="stat-hint">该社团主办的活动场次</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">累计报名</div>
            <div class="stat-value"><s:property value="clubStat.regCount"/><small>人次</small></div>
            <div class="stat-hint">有效报名记录数</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">累计签到</div>
            <div class="stat-value green"><s:property value="clubStat.checkinCount"/><small>人次</small></div>
            <div class="stat-hint">自助签到与管理员代签合计</div>
        </div>
        <div class="stat-card">
            <div class="stat-label">签到率</div>
            <div class="stat-value orange"><s:property value="clubStat.attendanceRate"/><small>%</small></div>
            <div class="stat-hint">累计签到 / 累计报名</div>
        </div>
    </div>
</s:else>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
