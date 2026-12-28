package com.clubsign.interceptor;

import java.util.Map;

import com.opensymphony.xwork2.ActionInvocation;
import com.opensymphony.xwork2.interceptor.AbstractInterceptor;

/**
 * 登录拦截器：未登录用户统一跳转到登录页。
 */
public class LoginInterceptor extends AbstractInterceptor {

    private static final long serialVersionUID = 1L;

    @Override
    public String intercept(ActionInvocation invocation) throws Exception {
        Map<String, Object> session = invocation.getInvocationContext().getSession();
        if (session.get("loginUser") == null) {
            session.put("flash", "请先登录后再进行操作");
            session.put("flashType", "error");
            return "login";
        }
        return invocation.invoke();
    }
}
