package com.clubsign.exception;

/**
 * 业务校验异常，异常信息直接展示给用户。
 */
public class BizException extends RuntimeException {

    private static final long serialVersionUID = 1L;

    public BizException(String message) {
        super(message);
    }
}
