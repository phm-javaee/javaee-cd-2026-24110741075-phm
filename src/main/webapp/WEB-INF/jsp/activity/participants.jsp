<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<a class="back-link" href="<%= ctx %>/activity_detail.action?id=<s:property value='activity.id'/>">&larr; 返回活动详情</a>

<div class="page-head">
    <div>
        <h1>报名名单</h1>
        <p class="subtitle">
            <s:property value="activity.title"/> ·
            <s:date name="activity.startTime" format="MM月dd日 HH:mm"/> ·
            <s:property value="activity.location"/>
        </p>
    </div>
    <div class="page-actions">
        <a class="btn btn-outline" href="<%= ctx %>/checkin_list.action">全部签到记录</a>
    </div>
</div>

<div class="stat-grid">
    <div class="stat-card">
        <div class="stat-label">有效报名</div>
        <div class="stat-value"><s:property value="activity.regCount"/><small>人</small></div>
        <div class="stat-hint">人数上限 <s:property value="activity.maxParticipants"/> 人</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">已签到</div>
        <div class="stat-value green"><s:property value="activity.checkinCount"/><small>人</small></div>
        <div class="stat-hint">可由管理员为学生代签到</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">签到率</div>
        <div class="stat-value orange"><s:property value="activity.attendanceRate"/><small>%</small></div>
        <div class="stat-hint">已签到 / 有效报名</div>
    </div>
    <div class="stat-card">
        <div class="stat-label">活动状态</div>
        <div class="stat-value" style="font-size:20px;padding-top:8px;">
            <span class="badge <s:property value='activity.statusCss'/>"><s:property value="activity.statusText"/></span>
        </div>
        <div class="stat-hint">报名截止 <s:date name="activity.signDeadline" format="MM月dd日 HH:mm"/></div>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">报名与签到明细</div>
            <div class="card-subtitle">共 <s:property value="registrations.size"/> 条记录（含已取消）</div>
        </div>
    </div>
    <s:if test="registrations.isEmpty()">
        <div class="empty">
            <div class="empty-mark">空</div>
            <p>该活动暂时还没有学生报名</p>
        </div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th style="width:52px;">序号</th>
                    <th>学生</th>
                    <th>报名时间</th>
                    <th>备注</th>
                    <th>报名状态</th>
                    <th>签到时间</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="registrations" var="r" status="st">
                    <tr>
                        <td><s:property value="#st.count"/></td>
                        <td>
                            <div class="title-cell"><s:property value="#r.realName"/></div>
                            <div class="muted"><s:property value="#r.username"/></div>
                        </td>
                        <td class="no-wrap"><s:date name="#r.regTime" format="MM月dd日 HH:mm"/></td>
                        <td><s:if test="#r.remark != null"><s:property value="#r.remark"/></s:if><s:else><span class="muted">-</span></s:else></td>
                        <td>
                            <s:if test="#r.status == 1">
                                <span class="badge badge-success">已报名</span>
                            </s:if>
                            <s:else><span class="badge badge-muted">已取消</span></s:else>
                        </td>
                        <td class="no-wrap">
                            <s:if test="#r.checkedIn">
                                <s:date name="#r.checkinTime" format="MM月dd日 HH:mm"/>
                                <div class="muted"><s:property value="#r.checkinTypeText"/></div>
                            </s:if>
                            <s:else><span class="badge badge-warning">未签到</span></s:else>
                        </td>
                        <td class="no-wrap">
                            <s:if test="#r.status == 1 && !#r.checkedIn">
                                <form class="inline-form" action="<%= ctx %>/checkin_manual.action" method="post">
                                    <input type="hidden" name="registrationId" value="<s:property value='#r.id'/>"/>
                                    <input type="hidden" name="activityId" value="<s:property value='activity.id'/>"/>
                                    <button type="submit" class="btn btn-success btn-sm">代签到</button>
                                </form>
                            </s:if>
                            <s:elseif test="#r.checkedIn">
                                <form class="inline-form" action="<%= ctx %>/checkin_revoke.action" method="post"
                                      onsubmit="return confirm('确认撤销该学生的签到记录吗？');">
                                    <input type="hidden" name="registrationId" value="<s:property value='#r.id'/>"/>
                                    <input type="hidden" name="activityId" value="<s:property value='activity.id'/>"/>
                                    <button type="submit" class="btn btn-danger btn-sm">撤销签到</button>
                                </form>
                            </s:elseif>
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
