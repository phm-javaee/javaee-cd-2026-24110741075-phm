<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>统计中心</h1>
        <p class="subtitle">从活动、社团两个维度统计报名人数与签到情况，掌握活动参与率</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-outline" href="<%= ctx %>/checkin_list.action">查看签到记录</a>
        <a class="btn btn-ghost" href="<%= ctx %>/activity_list.action">活动管理</a>
    </div>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">活动总数</div>
        <div class="stat-value"><s:property value="overview.totalActivities"/><small>个</small></div>
        <div class="stat-hint">草稿 <s:property value="overview.draftActivities"/> 个 · 已发布 <s:property value="overview.publishedActivities"/> 个</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">进行中活动</div>
        <div class="stat-value orange"><s:property value="overview.ongoingActivities"/><small>个</small></div>
        <div class="stat-hint">当前正在进行的活动场次</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">有效报名</div>
        <div class="stat-value"><s:property value="overview.totalRegs"/><small>人次</small></div>
        <div class="stat-hint">参与学生 <s:property value="overview.totalStudents"/> 人</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">签到总数</div>
        <div class="stat-value green"><s:property value="overview.totalCheckins"/><small>人次</small></div>
        <div class="stat-hint">自助签到与管理员代签合计</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">整体签到率</div>
        <div class="stat-value orange"><s:property value="overview.attendanceRate"/><small>%</small></div>
        <div class="stat-hint">签到总数 / 有效报名总数</div>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">活动维度统计</div>
            <div class="card-subtitle">每个活动的报名人数、签到人数与签到率</div>
        </div>
    </div>
    <s:if test="activityStats.isEmpty()">
        <div class="empty"><p>暂无活动统计数据</p></div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th>活动名称</th>
                    <th>主办社团</th>
                    <th>活动时间</th>
                    <th>状态</th>
                    <th>报名人数</th>
                    <th>签到人数</th>
                    <th>签到率</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="activityStats" var="a">
                    <tr>
                        <td>
                            <a class="title-cell" href="<%= ctx %>/activity_participants.action?id=<s:property value='#a.id'/>">
                                <s:property value="#a.title"/>
                            </a>
                            <div class="muted"><s:property value="#a.location"/></div>
                        </td>
                        <td><span class="club-chip"><s:property value="#a.clubName"/></span></td>
                        <td class="no-wrap"><s:date name="#a.startTime" format="MM月dd日 HH:mm"/></td>
                        <td><span class="badge <s:property value='#a.statusCss'/>"><s:property value="#a.statusText"/></span></td>
                        <td><s:property value="#a.regCount"/> 人</td>
                        <td><s:property value="#a.checkinCount"/> 人</td>
                        <td>
                            <div style="display:flex;align-items:center;gap:8px;">
                                <div class="progress" style="width:90px;"><span style="width:<s:property value='#a.attendanceRate'/>%"></span></div>
                                <span class="no-wrap"><s:property value="#a.attendanceRate"/>%</span>
                            </div>
                        </td>
                    </tr>
                </s:iterator>
                </tbody>
            </table>
        </div>
    </s:else>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">社团维度统计</div>
            <div class="card-subtitle">各社团的活动数量、累计报名与签到情况</div>
        </div>
    </div>
    <s:if test="clubStats.isEmpty()">
        <div class="empty"><p>暂无社团统计数据</p></div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th>社团名称</th>
                    <th>活动数量</th>
                    <th>累计报名</th>
                    <th>累计签到</th>
                    <th>签到率</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="clubStats" var="c">
                    <tr>
                        <td class="title-cell"><s:property value="#c.clubName"/></td>
                        <td><s:property value="#c.activityCount"/> 个</td>
                        <td><s:property value="#c.regCount"/> 人次</td>
                        <td><s:property value="#c.checkinCount"/> 人次</td>
                        <td>
                            <div style="display:flex;align-items:center;gap:8px;">
                                <div class="progress" style="width:90px;"><span style="width:<s:property value='#c.attendanceRate'/>%"></span></div>
                                <span class="no-wrap"><s:property value="#c.attendanceRate"/>%</span>
                            </div>
                        </td>
                    </tr>
                </s:iterator>
                </tbody>
            </table>
        </div>
    </s:else>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
