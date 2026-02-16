package com.mechat.common.result;

import lombok.Builder;
import lombok.Data;

import java.io.Serializable;

/**
 * 统一返回结果封装类
 * <p>所有API接口统一使用此类封装返回数据</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
public class Result<T> implements Serializable {

    /**
     * 响应码（200:成功 4xx:客户端错误 5xx:服务器错误）
     */
    private int code;

    /**
     * 响应消息
     */
    private String message;

    /**
     * 响应数据
     */
    private T data;

    /**
     * 成功响应（默认code=200）
     *
     * @param data 响应数据
     * @param <T> 数据类型
     * @return 成功响应对象
     */
    public static <T> Result<T> success(T data) {
        return Result.<T>builder()
                .code(200)
                .message("success")
                .data(data)
                .build();
    }

    /**
     * 成功响应（默认成功消息）
     *
     * @param <T> 数据类型
     * @return 成功响应对象
     */
    public static <T> Result<T> success() {
        return Result.<T>builder()
                .code(200)
                .message("success")
                .build();
    }

    /**
     * 错误响应（自定义码和消息）
     *
     * @param code 错误码
     * @param message 错误消息
     * @param <T> 数据类型
     * @return 错误响应对象
     */
    public static <T> Result<T> error(int code, String message) {
        return Result.<T>builder()
                .code(code)
                .message(message)
                .build();
    }

    /**
     * 错误响应（默认500错误码）
     *
     * @param message 错误消息
     * @param <T> 数据类型
     * @return 错误响应对象
     */
    public static <T> Result<T> error(String message) {
        return Result.<T>builder()
                .code(500)
                .message(message)
                .build();
    }
}
