package com.clubsign.action;

import java.util.Map;

import com.opensymphony.xwork2.ActionContext;
import com.opensymphony.xwork2.ActionSupport;

import com.clubsign.entity.User;
import com.clubsign.exception.BizException;

/**
 * Action 基类：登录用户、角色校验与一次性提示消息。
 */
public abstract class BaseAction extends ActionSupport {

    private static final long serialVersionUID = 1L;

    protected Map<String, Object> session() {
        return ActionContext.getContext().getSession();
    }

    protected User getLoginUser() {
        return (User) session().get("loginUser");
    }

    protected boolean isAdmin() {
        User user = getLoginUser();
        return user != null && user.isAdmin();
    }

    protected void requireAdmin() {
        if (!isAdmin()) {
            throw new BizException("该操作仅管理员可执行");
        }
    }

    protected void requireStudent() {
        User user = getLoginUser();
        if (user == null) {
            throw new BizException("请先登录");
        }
        if (user.isAdmin()) {
            throw new BizException("管理员无需报名或签到，请使用管理功能");
        }
    }

    protected void flashSuccess(String message) {
        session().put("flash", message);
        session().put("flashType", "success");
    }

    protected void flashError(String message) {
        session().put("flash", message);
        session().put("flashType", "error");
    }
}
