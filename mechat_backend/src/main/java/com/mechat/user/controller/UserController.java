package com.mechat.user.controller;

import com.mechat.common.result.Result;
import com.mechat.user.entity.User;
import com.mechat.user.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Set;

@RestController
@RequestMapping("/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GetMapping("/{userId}")
    public Result<User> getUser(@PathVariable Long userId) {
        return userService.findById(userId)
                .map(user -> {
                    user.setPassword(null);
                    return Result.success(user);
                })
                .orElse(Result.error(404, "用户不存在"));
    }

    @GetMapping("/search")
    public Result<List<User>> searchUsers(@RequestParam String keyword) {
        return Result.success(userService.searchByKeyword(keyword));
    }

    @GetMapping("/batch")
    public Result<List<User>> getUsersByIds(@RequestParam Set<Long> userIds) {
        return Result.success(userService.findByIds(userIds));
    }

    @GetMapping("/friends/{userId}")
    public Result<Set<Long>> getFriendIds(@PathVariable Long userId) {
        return Result.success(userService.getFriendIds(userId));
    }

    @PutMapping("/{userId}")
    public Result<User> updateUser(@PathVariable Long userId, @RequestBody User user) {
        user.setId(userId);
        userService.updateById(user);
        return Result.success(userService.findById(userId).orElse(null));
    }
}
