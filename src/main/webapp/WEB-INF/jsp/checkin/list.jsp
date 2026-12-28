<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>签到记录</h1>
        <p class="subtitle">全部活动的现场签到明细，按签到时间倒序排列</p>
    </div>
    <div class="page-actions">
        <a class="btn btn-ghost" href="<%= ctx %>/activity_list.action">返回活动管理</a>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <div>
            <div class="card-title">签到明细</div>
            <div class="card-subtitle">共 <s:property value="checkins.size"/> 条签到记录</div>
        </div>
    </div>
    <s:if test="checkins.isEmpty()">
        <div class="empty">
            <div class="empty-mark">空</div>
            <p>暂时还没有任何签到记录</p>
        </div>
    </s:if>
    <s:else>
        <div class="table-wrap">
            <table class="table">
                <thead>
                <tr>
                    <th>活动</th>
                    <th>学生</th>
                    <th>活动时间</th>
                    <th>签到时间</th>
                    <th>签到方式</th>
                    <th>操作人</th>
                </tr>
                </thead>
                <tbody>
                <s:iterator value="checkins" var="c">
                    <tr>
                        <td>
                            <div class="title-cell"><s:property value="#c.activityTitle"/></div>
                            <div class="muted"><s:property value="#c.activityLocation"/></div>
                        </td>
                        <td>
                            <div class="title-cell"><s:property value="#c.realName"/></div>
                            <div class="muted"><s:property value="#c.username"/></div>
                        </td>
                        <td class="no-wrap"><s:date name="#c.startTime" format="MM月dd日 HH:mm"/></td>
                        <td class="no-wrap"><s:date name="#c.checkinTime" format="MM月dd日 HH:mm"/></td>
                        <td>
                            <s:if test="#c.checkinType == 'ADMIN'">
                                <span class="badge badge-warning">管理员代签</span>
                            </s:if>
                            <s:else><span class="badge badge-success">自助签到</span></s:else>
                        </td>
                        <td>
                            <s:if test="#c.operatorName != null"><s:property value="#c.operatorName"/></s:if>
                            <s:else><span class="muted">学生本人</span></s:else>
                        </td>
                    </tr>
                </s:iterator>
                </tbody>
            </table>
        </div>
    </s:else>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
