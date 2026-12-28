<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/WEB-INF/jsp/common/header.jsp" %>

<a class="back-link" href="<%= ctx %>/activity_list.action">&larr; 返回活动列表</a>

<div class="page-head">
    <div>
        <h1><s:if test="id != null">编辑活动</s:if><s:else>新建活动</s:else></h1>
        <p class="subtitle">填写活动信息，保存为草稿后可随时发布；发布后学生即可报名</p>
    </div>
</div>

<div class="card form-card">
    <div class="card-body">
        <form action="<%= ctx %>/activity_save.action" method="post">
            <s:if test="id != null">
                <input type="hidden" name="id" value="<s:property value='id'/>"/>
            </s:if>

            <div class="form-grid">
                <div class="form-row full">
                    <label for="title">活动名称</label>
                    <input class="input" type="text" id="title" name="title" maxlength="100"
                           value="<s:property value='title'/>" placeholder="如：校园十佳歌手大赛" required/>
                </div>

                <div class="form-row">
                    <label for="clubId">主办社团</label>
                    <select class="select" id="clubId" name="clubId" required>
                        <option value="">请选择主办社团</option>
                        <s:iterator value="clubs" var="c">
                            <option value="<s:property value='#c.id'/>" <s:if test="#c.id == clubId">selected</s:if>>
                                <s:property value="#c.name"/>
                            </option>
                        </s:iterator>
                    </select>
                </div>

                <div class="form-row">
                    <label for="location">活动地点</label>
                    <input class="input" type="text" id="location" name="location" maxlength="100"
                           value="<s:property value='location'/>" placeholder="如：大学生活动中心" required/>
                </div>

                <div class="form-row">
                    <label for="startTimeStr">开始时间</label>
                    <input class="input" type="datetime-local" id="startTimeStr" name="startTimeStr"
                           value="<s:property value='startTimeStr'/>" required/>
                </div>

                <div class="form-row">
                    <label for="endTimeStr">结束时间</label>
                    <input class="input" type="datetime-local" id="endTimeStr" name="endTimeStr"
                           value="<s:property value='endTimeStr'/>" required/>
                </div>

                <div class="form-row">
                    <label for="signDeadlineStr">报名截止时间</label>
                    <input class="input" type="datetime-local" id="signDeadlineStr" name="signDeadlineStr"
                           value="<s:property value='signDeadlineStr'/>" required/>
                    <div class="form-hint">报名截止时间需早于活动开始时间</div>
                </div>

                <div class="form-row">
                    <label for="maxParticipants">人数上限</label>
                    <input class="input" type="number" id="maxParticipants" name="maxParticipants" min="1"
                           value="<s:property value='maxParticipants'/>" placeholder="如：50" required/>
                </div>

                <div class="form-row">
                    <label for="formStatus">活动状态</label>
                    <select class="select" id="formStatus" name="formStatus">
                        <option value="0" <s:if test="formStatus == 0">selected</s:if>>草稿（暂不开放报名）</option>
                        <option value="1" <s:if test="formStatus == 1">selected</s:if>>已发布（学生可报名）</option>
                        <option value="2" <s:if test="formStatus == 2">selected</s:if>>已结束</option>
                    </select>
                </div>

                <div class="form-row full">
                    <label for="description">活动介绍</label>
                    <textarea class="textarea" id="description" name="description"
                              placeholder="介绍活动内容、流程与注意事项"><s:property value="description"/></textarea>
                </div>
            </div>

            <div class="form-actions">
                <button type="submit" class="btn btn-primary">保存活动</button>
                <a class="btn btn-ghost" href="<%= ctx %>/activity_list.action">取消返回</a>
            </div>
        </form>
    </div>
</div>

<%@ include file="/WEB-INF/jsp/common/footer.jsp" %>
