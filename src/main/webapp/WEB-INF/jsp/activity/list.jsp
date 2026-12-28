<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<div class="page-head">
    <div>
        <h1>
            <s:if test="#session.loginUser.role == 'ADMIN'">活动管理</s:if>
            <s:else>活动广场</s:else>
        </h1>
        <p class="subtitle">
            <s:if test="#session.loginUser.role == 'ADMIN'">发布社团活动、查看报名名单并进行现场签到管理</s:if>
            <s:else>浏览社团活动，在线报名并完成现场签到</s:else>
        </p>
    </div>
    <div class="page-actions">
        <s:if test="#session.loginUser.role == 'ADMIN'">
            <a class="btn btn-primary" href="<%= ctx %>/activity_add.action">新建活动</a>
        </s:if>
        <s:else>
            <a class="btn btn-outline" href="<%= ctx %>/registration_my.action">我的报名</a>
        </s:else>
    </div>
</div>

<div class="card" style="margin-bottom:18px;">
    <div class="card-body toolbar">
        <form class="filter-form" action="<%= ctx %>/activity_list.action" method="get">
            <input class="input" type="text" name="keyword" value="<s:property value='keyword'/>"
                   placeholder="搜索活动名称、社团或地点"/>
            <select class="select" name="status">
                <option value="">全部状态</option>
                <option value="0" <s:if test='status == "0"'>selected</s:if>>草稿</option>
                <option value="1" <s:if test='status == "1"'>selected</s:if>>已发布</option>
                <option value="2" <s:if test='status == "2"'>selected</s:if>>已结束</option>
            </select>
            <button type="submit" class="btn btn-primary">搜索</button>
            <a class="btn btn-ghost" href="<%= ctx %>/activity_list.action">重置</a>
        </form>
        <span class="counts">共 <s:property value="activities.size"/> 个活动</span>
    </div>
</div>

<s:if test="activities.isEmpty()">
    <div class="card">
        <div class="empty">
            <div class="empty-mark">空</div>
            <p>暂时没有符合条件的活动</p>
            <s:if test="#session.loginUser.role == 'ADMIN'">
                <a class="btn btn-primary" href="<%= ctx %>/activity_add.action">创建第一个活动</a>
            </s:if>
            <s:else>
                <a class="btn btn-outline" href="<%= ctx %>/activity_list.action">查看全部活动</a>
            </s:else>
        </div>
    </div>
</s:if>
<s:else>
<div class="grid-activity">
    <s:iterator value="activities" var="a">
        <s:set var="myReg" value="myRegistrations[#a.id]"/>
        <article class="activity-card <s:property value='#a.cardCss'/>">
            <div class="act-top">
                <span class="club-chip"><s:property value="#a.clubName"/></span>
                <span class="badge <s:property value='#a.statusCss'/>"><s:property value="#a.statusText"/></span>
            </div>
            <h3 class="act-title"><s:property value="#a.title"/></h3>
            <ul class="act-meta">
                <li><span class="meta-k">活动时间</span>
                    <span><s:date name="#a.startTime" format="MM月dd日 HH:mm"/> - <s:date name="#a.endTime" format="MM月dd日 HH:mm"/></span>
                </li>
                <li><span class="meta-k">活动地点</span><span><s:property value="#a.location"/></span></li>
                <li><span class="meta-k">报名截止</span><span><s:date name="#a.signDeadline" format="MM月dd日 HH:mm"/></span></li>
            </ul>
            <div class="capacity">
                <div class="progress"><span style="width:<s:property value='#a.capacityRate'/>%"></span></div>
                <div class="capacity-text">已报名 <b><s:property value="#a.regCount"/></b> / <s:property value="#a.maxParticipants"/> 人</div>
            </div>
            <div class="act-foot">
                <span class="counts">签到 <s:property value="#a.checkinCount"/> 人 · 签到率 <s:property value="#a.attendanceRate"/>%</span>
                <div class="card-actions">
                    <s:if test="#session.loginUser.role == 'ADMIN'">
                        <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#a.id'/>">详情</a>
                        <a class="btn btn-outline btn-sm" href="<%= ctx %>/activity_participants.action?id=<s:property value='#a.id'/>">报名名单</a>
                        <s:if test="#a.status == 0">
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_edit.action?id=<s:property value='#a.id'/>">编辑</a>
                            <form class="inline-form" action="<%= ctx %>/activity_publish.action" method="post">
                                <input type="hidden" name="id" value="<s:property value='#a.id'/>"/>
                                <button type="submit" class="btn btn-success btn-sm">发布</button>
                            </form>
                        </s:if>
                        <s:elseif test="#a.status == 1">
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_edit.action?id=<s:property value='#a.id'/>">编辑</a>
                            <form class="inline-form" action="<%= ctx %>/activity_close.action" method="post"
                                  onsubmit="return confirm('确认结束该活动吗？');">
                                <input type="hidden" name="id" value="<s:property value='#a.id'/>"/>
                                <button type="submit" class="btn btn-ghost btn-sm">结束</button>
                            </form>
                        </s:elseif>
                        <s:if test="#a.status != 1">
                            <form class="inline-form" action="<%= ctx %>/activity_delete.action" method="post"
                                  onsubmit="return confirm('确定删除该活动吗？');">
                                <input type="hidden" name="id" value="<s:property value='#a.id'/>"/>
                                <button type="submit" class="btn btn-danger btn-sm">删除</button>
                            </form>
                        </s:if>
                    </s:if>
                    <s:else>
                        <s:if test="#myReg != null && #myReg.status == 1">
                            <span class="badge badge-success">已报名</span>
                            <s:if test="#myReg.canCheckIn">
                                <form class="inline-form" action="<%= ctx %>/checkin_do.action" method="post">
                                <input type="hidden" name="registrationId" value="<s:property value='#myReg.id'/>"/>
                                <input type="hidden" name="activityId" value="<s:property value='#a.id'/>"/>
                                <button type="submit" class="btn btn-success btn-sm">立即签到</button>
                                </form>
                            </s:if>
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#a.id'/>">查看详情</a>
                        </s:if>
                        <s:elseif test="#a.registrationOpen">
                            <s:if test="#myReg != null">
                                <span class="badge badge-muted">已取消</span>
                            </s:if>
                            <form class="inline-form" action="<%= ctx %>/registration_register.action" method="post">
                                <input type="hidden" name="activityId" value="<s:property value='#a.id'/>"/>
                                <button type="submit" class="btn btn-primary btn-sm">立即报名</button>
                            </form>
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#a.id'/>">详情</a>
                        </s:elseif>
                        <s:else>
                            <span class="badge badge-muted">
                                <s:if test="#a.full">名额已满</s:if>
                                <s:elseif test="#a.status == 2">活动已结束</s:elseif>
                                <s:else>报名已截止</s:else>
                            </span>
                            <a class="btn btn-ghost btn-sm" href="<%= ctx %>/activity_detail.action?id=<s:property value='#a.id'/>">查看详情</a>
                        </s:else>
                    </s:else>
                </div>
            </div>
        </article>
    </s:iterator>
</div>
</s:else>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
