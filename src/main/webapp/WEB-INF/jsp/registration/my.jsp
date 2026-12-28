<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>我的报名</h1>
        <p class="subtitle">查看报名记录、完成现场签到或取消尚未开始的报名</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-outline" href="<%= ctx %>/activity_list.action">去活动广场</a>
        <a class="btn btn-ghost" href="<%= ctx %>/stat_mine.action">我的统计</a>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">报名记录</div>
            <div class="card-subtitle">共 <s:property value="registrations.size"/> 条记录</div>
        </div>
    </div>
    <s:if test="registrations.isEmpty()">
        <div class="empty">
            <div class="empty-mark">空</div>
            <p>你还没有报名任何活动</p>
            <a class="btn btn-primary" href="<%= ctx %>/activity_list.action">去报名活动</a>
        </div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th>活动</th>
                    <th>活动时间</th>
                    <th>报名时间</th>
                    <th>报名状态</th>
                    <th>签到状态</th>
                    <th>操作</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="registrations" var="r">
                    <tr>
                        <td>
                            <div class="title-cell"><s:property value="#r.activityTitle"/></div>
                            <div class="muted"><s:property value="#r.activityLocation"/></div>
                        </td>
                        <td class="no-wrap">
                            <s:date name="#r.startTime" format="MM月dd日 HH:mm"/>
                            <div class="muted">至 <s:date name="#r.endTime" format="MM月dd日 HH:mm"/></div>
                        </td>
                        <td class="no-wrap"><s:date name="#r.regTime" format="MM月dd日 HH:mm"/></td>
                        <td>
                            <s:if test="#r.status == 1">
                                <span class="badge badge-success">已报名</span>
                            </s:if>
                            <s:else><span class="badge badge-muted">已取消</span></s:else>
                        </td>
                        <td class="no-wrap">
                            <s:if test="#r.checkedIn">
                                <span class="badge badge-success">已签到</span>
                                <div class="muted"><s:date name="#r.checkinTime" format="MM月dd日 HH:mm"/> · <s:property value="#r.checkinTypeText"/></div>
                            </s:if>
                            <s:else><span class="badge badge-warning">未签到</span></s:else>
                        </td>
                        <td class="no-wrap">
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#r.activityId'/>">详情</a>
                            <s:if test="#r.canCheckIn">
                                <form class="inline-form" action="<%= ctx %>/checkin_do.action" method="post">
                                    <input type="hidden" name="registrationId" value="<s:property value='#r.id'/>"/>
                                    <button type="submit" class="btn btn-success btn-sm">签到</button>
                                </form>
                            </s:if>
                            <s:if test="#r.canCancel">
                                <form class="inline-form" action="<%= ctx %>/registration_cancel.action" method="post"
                                      onsubmit="return confirm('确认取消报名吗？');">
                                    <input type="hidden" name="registrationId" value="<s:property value='#r.id'/>"/>
                                    <button type="submit" class="btn btn-danger btn-sm">取消报名</button>
                                </form>
                            </s:if>
                            <s:if test="#r.status == 0">
                                <a class="btn btn-outline btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#r.activityId'/>">重新报名</a>
                            </s:if>
                        </td>
                    </tr>
                </s:iterator>
                </tbody>
            </table>
        </div>
    </s:else>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
