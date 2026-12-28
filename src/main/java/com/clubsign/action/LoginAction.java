package com.clubsign.action;

import com.clubsign.entity.User;
import com.clubsign.exception.BizException;
import com.clubsign.service.UserService;

public class LoginAction extends BaseAction {

    private static final long serialVersionUID = 1L;

    private final UserService userService = new UserService();

    private String username;
    private String password;

    public String input() {
        if (getLoginUser() != null) {
            return "logged";
        }
        return "login";
    }

    public String doLogin() {
        try {
            User user = userService.login(username, password);
            session().put("loginUser", user);
            return SUCCESS;
        } catch (BizException e) {
            addActionError(e.getMessage());
            return "login";
        }
    }

    public String logout() {
        session().clear();
        session().put("flash", "已安全退出登录");
        session().put("flashType", "success");
        return "logout";
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
