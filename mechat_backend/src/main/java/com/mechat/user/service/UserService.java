package com.mechat.user.service;

import com.mechat.user.entity.User;
import com.mechat.user.repository.UserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.Optional;
import java.util.Set;

/**
 * 用户服务
 * <p>提供用户注册、登录、信息查询等功能</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class UserService {

    /**
     * 用户数据访问层
     */
    private final UserMapper userMapper;

    /**
     * 密码加密器
     */
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    /**
     * 用户名密码注册
     *
     * @param username 用户名
     * @param password 密码
     * @return 注册后的用户信息
     * @throws RuntimeException 当用户名已存在时抛出
     */
    public User register(String username, String password) {
        if (userMapper.findByUsername(username) != null) {
            throw new RuntimeException("用户名已存在");
        }

        User user = User.builder()
                .username(username)
                .password(passwordEncoder.encode(password))
                .nickname(username)
                .status(1)
                .build();

        userMapper.insert(user);
        log.info("用户注册成功: userId={}", user.getId());
        return user;
    }

    /**
     * 手机号注册
     *
     * @param phone 手机号
     * @param code 验证码
     * @param password 密码
     * @param nickname 昵称
     * @return 注册后的用户信息
     * @throws RuntimeException 当验证码错误或手机号已注册时抛出
     */
    public User registerByPhone(String phone, String code, String password, String nickname) {
        // 简化版验证码校验，生产环境应该从 Redis 获取验证码
        if (!"123456".equals(code)) {
            throw new RuntimeException("验证码错误");
        }

        // 检查手机号是否已注册
        if (userMapper.findByPhone(phone) != null) {
            throw new RuntimeException("手机号已注册");
        }

        User user = User.builder()
                .username(phone)  // 使用手机号作为用户名
                .phone(phone)
                .password(passwordEncoder.encode(password))
                .nickname(nickname)
                .status(1)
                .build();

        userMapper.insert(user);
        log.info("用户注册成功: userId={}, phone={}", user.getId(), phone);
        return user;
    }

    /**
     * 用户名密码登录
     *
     * @param username 用户名
     * @param password 密码
     * @return 登录用户信息
     * @throws RuntimeException 当用户不存在、密码错误或用户被禁用时抛出
     */
    public User login(String username, String password) {
        Long userId = userMapper.findByUsername(username);
        if (userId == null) {
            throw new RuntimeException("用户不存在");
        }

        User user = userMapper.selectById(userId);
        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new RuntimeException("密码错误");
        }

        if (user.getStatus() != 1) {
            throw new RuntimeException("用户已被禁用");
        }

        log.info("用户登录成功: userId={}", user.getId());
        return user;
    }

    /**
     * 手机号密码登录
     *
     * @param phone 手机号
     * @param password 密码
     * @return 登录用户信息
     * @throws RuntimeException 当用户不存在、密码错误或用户被禁用时抛出
     */
    public User loginByPhone(String phone, String password) {
        Long userId = userMapper.findByPhone(phone);
        if (userId == null) {
            throw new RuntimeException("用户不存在");
        }

        User user = userMapper.selectById(userId);
        if (!passwordEncoder.matches(password, user.getPassword())) {
            throw new RuntimeException("密码错误");
        }

        if (user.getStatus() != 1) {
            throw new RuntimeException("用户已被禁用");
        }

        log.info("用户登录成功: userId={}, phone={}", user.getId(), phone);
        return user;
    }

    /**
     * 根据用户ID查询用户信息
     *
     * @param userId 用户ID
     * @return 用户信息
     */
    public Optional<User> findById(Long userId) {
        return Optional.ofNullable(userMapper.selectById(userId));
    }

    /**
     * 根据用户名查询用户信息
     *
     * @param username 用户名
     * @return 用户信息
     */
    public User findByUsername(String username) {
        Long userId = userMapper.findByUsername(username);
        return userId != null ? userMapper.selectById(userId) : null;
    }

    /**
     * 检查用户名是否存在
     *
     * @param username 用户名
     * @return true-存在 false-不存在
     */
    public boolean isUsernameExists(String username) {
        return userMapper.findByUsername(username) != null;
    }

    /**
     * 更新用户最后登录信息
     *
     * @param userId 用户ID
     * @param ip 登录IP
     */
    public void updateLastLogin(Long userId, String ip) {
        User user = User.builder()
                .id(userId)
                .lastLoginTime(java.time.LocalDateTime.now())
                .lastLoginIp(ip)
                .build();
        userMapper.updateById(user);
    }

    /**
     * 批量查询用户信息
     *
     * @param userIds 用户ID集合
     * @return 用户列表
     */
    public List<User> findByIds(Set<Long> userIds) {
        return userMapper.selectBatchIds(userIds);
    }

    /**
     * 获取用户的好友ID列表（待实现）
     *
     * @param userId 用户ID
     * @return 好友ID集合
     */
    public Set<Long> getFriendIds(Long userId) {
        return Set.of();
    }

    /**
     * 更新用户信息
     *
     * @param user 用户信息
     */
    public void updateById(User user) {
        userMapper.updateById(user);
    }

    /**
     * 根据关键词搜索用户
     *
     * @param keyword 搜索关键词（用户名、昵称、手机号）
     * @return 用户列表（密码已置空）
     */
    public List<User> searchByKeyword(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return List.of();
        }
        List<User> users = userMapper.searchByKeyword(keyword.trim());
        users.forEach(u -> u.setPassword(null));
        return users;
    }
}
