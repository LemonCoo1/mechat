package com.mechat.friend.controller;

import com.mechat.common.result.Result;
import com.mechat.friend.dto.FriendDto;
import com.mechat.friend.dto.FriendRequestDto;
import com.mechat.friend.dto.FriendRequestResponseDto;
import com.mechat.friend.service.FriendService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 好友控制器
 * <p>处理好友关系相关请求</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@RestController
@RequestMapping("/friends")
@RequiredArgsConstructor
public class FriendController {

    /**
     * 好友服务
     */
    private final FriendService friendService;

    /**
     * 获取好友列表
     *
     * @param userId 当前登录用户ID
     * @return 好友列表（包含用户详细信息）
     */
    @GetMapping
    public Result<List<FriendDto>> getFriends(@AuthenticationPrincipal Long userId) {
        return Result.success(friendService.getFriendsWithUserInfo(userId));
    }

    /**
     * 发送好友请求
     *
     * @param userId 当前登录用户ID
     * @param request 好友请求参数
     * @return 操作结果
     */
    @PostMapping("/request")
    public Result<Void> sendFriendRequest(@AuthenticationPrincipal Long userId,
                                          @RequestBody FriendRequestDto request) {
        friendService.addFriend(userId, request.getToUserId(), null, request.getMessage());
        return Result.success();
    }

    /**
     * 接受好友请求
     *
     * @param userId 当前登录用户ID
     * @param requestId 请求ID
     * @return 操作结果
     */
    @PostMapping("/request/{requestId}/accept")
    public Result<Void> acceptRequest(@AuthenticationPrincipal Long userId,
                                      @PathVariable Long requestId) {
        friendService.acceptFriendRequest(requestId, userId);
        return Result.success();
    }

    /**
     * 拒绝好友请求
     *
     * @param userId 当前登录用户ID
     * @param requestId 请求ID
     * @return 操作结果
     */
    @PostMapping("/request/{requestId}/reject")
    public Result<Void> rejectRequest(@AuthenticationPrincipal Long userId,
                                      @PathVariable Long requestId) {
        friendService.rejectFriendRequest(requestId, userId);
        return Result.success();
    }

    /**
     * 获取好友请求列表（所有状态）
     *
     * @param userId 当前登录用户ID
     * @return 请求列表（包含发送者用户详细信息）
     */
    @GetMapping("/requests")
    public Result<List<FriendRequestResponseDto>> getRequests(@AuthenticationPrincipal Long userId) {
        return Result.success(friendService.getAllRequestsWithUserInfo(userId));
    }

    /**
     * 删除好友
     *
     * @param userId 当前登录用户ID
     * @param friendId 好友用户ID
     * @return 操作结果
     */
    @DeleteMapping("/{friendId}")
    public Result<Void> deleteFriend(@AuthenticationPrincipal Long userId,
                                    @PathVariable Long friendId) {
        friendService.deleteFriend(userId, friendId);
        return Result.success();
    }

    /**
     * 获取与目标用户的好友关系状态
     *
     * @param userId 当前登录用户ID
     * @param targetUserId 目标用户ID
     * @return 状态码（0-可添加 1-已是好友 2-已发送请求 3-对方发送请求）
     */
    @GetMapping("/status/{targetUserId}")
    public Result<Integer> getFriendStatus(@AuthenticationPrincipal Long userId,
                                           @PathVariable Long targetUserId) {
        return Result.success(friendService.getFriendRequestStatus(userId, targetUserId));
    }
}
