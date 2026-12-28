package com.clubsign.service;

import com.clubsign.dao.UserDao;
import com.clubsign.entity.User;
import com.clubsign.exception.BizException;

public class UserService {

    private final UserDao userDao = new UserDao();

    public User login(String username, String password) {
        if (username == null || username.trim().isEmpty()) {
            throw new BizException("请输入用户名");
        }
        if (password == null || password.isEmpty()) {
            throw new BizException("请输入密码");
        }
        User user = userDao.findByUsername(username.trim());
        if (user == null || !user.getPassword().equals(password)) {
            throw new BizException("用户名或密码不正确");
        }
        return user;
    }
}
