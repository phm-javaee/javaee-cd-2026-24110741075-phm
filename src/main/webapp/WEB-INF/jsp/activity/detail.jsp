<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<a class="back-link" href="<%= ctx %>/activity_list.action">&larr; 返回活动列表</a>

<div class="detail-grid">
    <div class="card <s:property value='activity.cardCss'/>">
        <div class="card-body">
            <div class="detail-title-row">
                <span class="club-chip"><s:property value="activity.clubName"/></span>
                <span class="badge <s:property value='activity.statusCss'/>"><s:property value="activity.statusText"/></span>
            </div>
            <h1 class="detail-title"><s:property value="activity.title"/></h1>

            <div class="meta-grid" style="margin-top:16px;">
                <div class="meta-item">
                    <div class="meta-label">活动时间</div>
                    <div class="meta-value">
                        <s:date name="activity.startTime" format="yyyy年MM月dd日 HH:mm"/>
                        &nbsp;至&nbsp;
                        <s:date name="activity.endTime" format="yyyy年MM月dd日 HH:mm"/>
                    </div>
                </div>
                <div class="meta-item">
                    <div class="meta-label">报名截止时间</div>
                    <div class="meta-value"><s:date name="activity.signDeadline" format="yyyy年MM月dd日 HH:mm"/></div>
                </div>
                <div class="meta-item">
                    <div class="meta-label">活动地点</div>
                    <div class="meta-value"><s:property value="activity.location"/></div>
                </div>
                <div class="meta-item">
                    <div class="meta-label">主办社团</div>
                    <div class="meta-value"><s:property value="activity.clubName"/></div>
                </div>
                <div class="meta-item">
                    <div class="meta-label">报名 / 人数上限</div>
                    <div class="meta-value"><s:property value="activity.regCount"/> / <s:property value="activity.maxParticipants"/> 人</div>
                </div>
                <div class="meta-item">
                    <div class="meta-label">签到人数 / 签到率</div>
                    <div class="meta-value"><s:property value="activity.checkinCount"/> 人 · <s:property value="activity.attendanceRate"/>%</div>
                </div>
            </div>

            <h3 class="desc-title">活动介绍</h3>
            <div class="desc"><s:property value="activity.description"/></div>
        </div>
    </div>

    <div class="card side-card">
        <div class="card-head">
            <div>
                <div class="card-title">
                    <s:if test="#session.loginUser.role == 'ADMIN'">活动管理</s:if>
                    <s:else>报名与签到</s:else>
                </div>
                <div class="card-subtitle">活动编号 #<s:property value="activity.id"/></div>
            </div>
        </div>
        <div class="card-body">
            <s:if test="#session.loginUser.role == 'ADMIN'">
                <ul class="info-list">
                    <li><span class="label">报名人数</span><span><s:property value="activity.regCount"/> 人</span></li>
                    <li><span class="label">签到人数</span><span><s:property value="activity.checkinCount"/> 人</span></li>
                    <li><span class="label">报名开放</span>
                        <span><s:if test="activity.registrationOpen">是</s:if><s:else>否</s:else></span>
                    </li>
                </ul>
                <div class="side-actions">
                    <a class="btn btn-primary" href="<%= ctx %>/activity_participants.action?id=<s:property value='activity.id'/>">查看报名名单</a>
                    <a class="btn btn-outline" href="<%= ctx %>/activity_edit.action?id=<s:property value='activity.id'/>">编辑活动</a>
                    <s:if test="activity.status == 0">
                        <form action="<%= ctx %>/activity_publish.action" method="post">
                            <input type="hidden" name="id" value="<s:property value='activity.id'/>"/>
                            <button type="submit" class="btn btn-success btn-block">发布活动</button>
                        </form>
                    </s:if>
                    <s:if test="activity.status == 1">
                        <form action="<%= ctx %>/activity_close.action" method="post"
                              onsubmit="return confirm('确认结束该活动吗？');">
                            <input type="hidden" name="id" value="<s:property value='activity.id'/>"/>
                            <button type="submit" class="btn btn-ghost btn-block">结束活动</button>
                        </form>
                    </s:if>
                </div>
                <div class="tip-box">学生报名后由管理员在“报名名单”中核对身份，可在此处为学生代签到或撤销签到。</div>
            </s:if>
            <s:else>
                <s:if test="myRegistration == null || myRegistration.status == 0">
                    <ul class="info-list">
                        <li><span class="label">剩余名额</span>
                            <span><s:property value="activity.maxParticipants - activity.regCount"/> 人</span>
                        </li>
                        <li><span class="label">报名状态</span>
                            <span>
                                <s:if test="myRegistration != null"><span class="badge badge-muted">已取消</span></s:if>
                                <s:else><span class="badge badge-muted">未报名</span></s:else>
                            </span>
                        </li>
                    </ul>
                    <s:if test="activity.registrationOpen">
                        <form action="<%= ctx %>/registration_register.action" method="post">
                            <input type="hidden" name="activityId" value="<s:property value='activity.id'/>"/>
                            <label for="remark">报名备注（选填）</label>
                            <input class="input" type="text" id="remark" name="remark" maxlength="100"
                                   placeholder="如：准时到场 / 需要请假等"/>
                            <button type="submit" class="btn btn-primary btn-block" style="margin-top:14px;">确认报名</button>
                        </form>
                    </s:if>
                    <s:else>
                        <div class="tip-box">
                            <s:if test="activity.full">报名名额已满，暂无法报名。</s:if>
                            <s:elseif test="activity.status == 2">活动已结束，无法报名。</s:elseif>
                            <s:else>该活动报名已截止。</s:else>
                        </div>
                    </s:else>
                </s:if>
                <s:else>
                    <ul class="info-list">
                        <li><span class="label">报名状态</span><span class="badge badge-success">已报名</span></li>
                        <li><span class="label">报名时间</span><span><s:date name="myRegistration.regTime" format="MM月dd日 HH:mm"/></span></li>
                        <li><span class="label">签到状态</span>
                            <span>
                                <s:if test="myRegistration.checkedIn">
                                    <span class="badge badge-success">已签到</span>
                                </s:if>
                                <s:else><span class="badge badge-warning">未签到</span></s:else>
                            </span>
                        </li>
                        <s:if test="myRegistration.checkedIn">
                            <li><span class="label">签到时间</span>
                                <span><s:date name="myRegistration.checkinTime" format="MM月dd日 HH:mm"/>
                                    · <s:property value="myRegistration.checkinTypeText"/></span>
                            </li>
                        </s:if>
                    </ul>
                    <div class="side-actions">
                        <s:if test="myRegistration.canCheckIn">
                            <form action="<%= ctx %>/checkin_do.action" method="post">
                                <input type="hidden" name="registrationId" value="<s:property value='myRegistration.id'/>"/>
                                <input type="hidden" name="activityId" value="<s:property value='activity.id'/>"/>
                                <button type="submit" class="btn btn-success btn-block">立即签到</button>
                            </form>
                        </s:if>
                        <s:if test="myRegistration.canCancel">
                            <form action="<%= ctx %>/registration_cancel.action" method="post"
                                  onsubmit="return confirm('确认取消报名吗？');">
                                <input type="hidden" name="registrationId" value="<s:property value='myRegistration.id'/>"/>
                                <input type="hidden" name="activityId" value="<s:property value='activity.id'/>"/>
                                <button type="submit" class="btn btn-danger btn-block">取消报名</button>
                            </form>
                        </s:if>
                    </div>
                    <s:if test="!myRegistration.checkedIn">
                        <div class="tip-box">
                            签到时间：活动开始前 30 分钟至活动结束。
                            <s:if test="!myRegistration.canCheckIn">当前不在签到时间范围内。</s:if>
                        </div>
                    </s:if>
                </s:else>
            </s:else>
        </div>
    </div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
