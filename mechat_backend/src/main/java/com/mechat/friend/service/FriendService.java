package com.mechat.friend.service;

import com.mechat.friend.dto.FriendDto;
import com.mechat.friend.dto.FriendRequestResponseDto;
import com.mechat.friend.entity.FriendRequest;
import com.mechat.friend.entity.Friendship;
import com.mechat.friend.repository.FriendRequestMapper;
import com.mechat.friend.repository.FriendshipMapper;
import com.mechat.user.entity.User;
import com.mechat.user.repository.UserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;

/**
 * 好友服务
 * <p>提供好友关系管理、好友请求处理等功能</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class FriendService {

    /**
     * 好友关系数据访问层
     */
    private final FriendshipMapper friendshipMapper;

    /**
     * 好友请求数据访问层
     */
    private final FriendRequestMapper friendRequestMapper;

    /**
     * 用户数据访问层
     */
    private final UserMapper userMapper;

    /**
     * 获取用户的好友ID集合
     *
     * @param userId 用户ID
     * @return 好友ID集合
     */
    public Set<Long> getFriendIds(Long userId) {
        return friendshipMapper.findFriendIdsByUserId(userId);
    }

    /**
     * 获取用户的好友关系列表
     *
     * @param userId 用户ID
     * @return 好友关系列表
     */
    public List<Friendship> getFriends(Long userId) {
        return friendshipMapper.findByUserId(userId);
    }

    /**
     * 获取用户的好友列表（包含用户信息）
     *
     * @param userId 用户ID
     * @return 好友列表（包含好友用户详细信息）
     */
    public List<FriendDto> getFriendsWithUserInfo(Long userId) {
        List<Friendship> friendships = friendshipMapper.findByUserId(userId);
        List<FriendDto> result = new ArrayList<>();
        for (Friendship friendship : friendships) {
            User friendUser = userMapper.selectById(friendship.getFriendId());
            result.add(FriendDto.fromEntity(friendship, friendUser));
        }
        return result;
    }

    /**
     * 发送好友请求
     *
     * @param userId 发起请求的用户ID
     * @param friendId 目标用户ID
     * @param remark 备注信息
     * @param message 验证消息
     * @throws RuntimeException 当已是好友关系时抛出
     */
    @Transactional
    public void addFriend(Long userId, Long friendId, String remark, String message) {
        if (friendshipMapper.findByUserAndFriend(userId, friendId) != null) {
            throw new RuntimeException("已经是好友关系");
        }

        FriendRequest request = FriendRequest.builder()
                .fromUserId(userId)
                .toUserId(friendId)
                .message(message)
                .status(0)
                .build();

        friendRequestMapper.insert(request);
        log.info("发送好友申请: fromUserId={}, toUserId={}", userId, friendId);
    }

    /**
     * 接受好友请求
     *
     * @param requestId 请求ID
     * @param userId 当前用户ID
     * @throws RuntimeException 当请求不存在或无权限处理时抛出
     */
    @Transactional
    public void acceptFriendRequest(Long requestId, Long userId) {
        FriendRequest request = friendRequestMapper.selectById(requestId);
        if (request == null || !request.getToUserId().equals(userId)) {
            throw new RuntimeException("申请不存在或无权限处理");
        }

        request.setStatus(1);
        request.setHandleTime(LocalDateTime.now());
        friendRequestMapper.updateById(request);

        Friendship friendship1 = Friendship.builder()
                .userId(userId)
                .friendId(request.getFromUserId())
                .build();
        friendshipMapper.insert(friendship1);

        Friendship friendship2 = Friendship.builder()
                .userId(request.getFromUserId())
                .friendId(userId)
                .build();
        friendshipMapper.insert(friendship2);

        log.info("接受好友申请: requestId={}", requestId);
    }

    /**
     * 拒绝好友请求
     *
     * @param requestId 请求ID
     * @param userId 当前用户ID
     * @throws RuntimeException 当请求不存在或无权限处理时抛出
     */
    @Transactional
    public void rejectFriendRequest(Long requestId, Long userId) {
        FriendRequest request = friendRequestMapper.selectById(requestId);
        if (request == null || !request.getToUserId().equals(userId)) {
            throw new RuntimeException("申请不存在或无权限处理");
        }

        request.setStatus(2);
        request.setHandleTime(LocalDateTime.now());
        friendRequestMapper.updateById(request);

        log.info("拒绝好友申请: requestId={}", requestId);
    }

    /**
     * 获取待处理的好友请求列表
     *
     * @param userId 用户ID
     * @return 待处理的请求列表
     */
    public List<FriendRequest> getPendingRequests(Long userId) {
        return friendRequestMapper.findPendingRequestsByUserId(userId);
    }

    /**
     * 获取待处理的好友请求列表（包含发送者信息）
     *
     * @param userId 用户ID
     * @return 待处理的请求列表（包含发送者用户详细信息）
     */
    public List<FriendRequestResponseDto> getPendingRequestsWithUserInfo(Long userId) {
        List<FriendRequest> requests = friendRequestMapper.findPendingRequestsByUserId(userId);
        List<FriendRequestResponseDto> result = new ArrayList<>();
        for (FriendRequest request : requests) {
            User fromUser = userMapper.selectById(request.getFromUserId());
            result.add(FriendRequestResponseDto.fromEntity(request, fromUser));
        }
        return result;
    }

    /**
     * 获取所有好友请求列表（包含发送者信息，所有状态）
     *
     * @param userId 用户ID
     * @return 所有好友请求列表（包含发送者用户详细信息）
     */
    public List<FriendRequestResponseDto> getAllRequestsWithUserInfo(Long userId) {
        List<FriendRequest> requests = friendRequestMapper.findAllRequestsByUserId(userId);
        List<FriendRequestResponseDto> result = new ArrayList<>();
        for (FriendRequest request : requests) {
            User fromUser = userMapper.selectById(request.getFromUserId());
            result.add(FriendRequestResponseDto.fromEntity(request, fromUser));
        }
        return result;
    }

    /**
     * 删除好友关系
     *
     * @param userId 当前用户ID
     * @param friendId 好友用户ID
     */
    @Transactional
    public void deleteFriend(Long userId, Long friendId) {
        friendshipMapper.deleteByUserAndFriend(userId, friendId);
        friendshipMapper.deleteByUserAndFriend(friendId, userId);
        friendRequestMapper.deleteBetweenUsers(userId, friendId);
        log.info("删除好友: userId={}, friendId={}", userId, friendId);
    }

    /**
     * 检查是否是好友关系
     *
     * @param userId 用户ID
     * @param friendId 目标用户ID
     * @return true-是好友 false-不是好友
     */
    public boolean isFriend(Long userId, Long friendId) {
        return friendshipMapper.findByUserAndFriend(userId, friendId) != null;
    }

    /**
     * 检查是否有待处理的好友请求
     *
     * @param userId 用户ID
     * @param targetUserId 目标用户ID
     * @return true-有待处理请求 false-无
     */
    public boolean hasPendingRequest(Long userId, Long targetUserId) {
        List<FriendRequest> requests = friendRequestMapper.findBetweenUsers(userId, targetUserId);
        return requests.stream().anyMatch(r -> r.getStatus() == 0);
    }

    /**
     * 获取好友关系状态
     *
     * @param userId 用户ID
     * @param targetUserId 目标用户ID
     * @return 状态码（0-可添加 1-已是好友 2-已发送请求 3-对方发送请求）
     */
    public Integer getFriendRequestStatus(Long userId, Long targetUserId) {
        if (isFriend(userId, targetUserId)) {
            return 1; // 已是好友
        }
        List<FriendRequest> requests = friendRequestMapper.findBetweenUsers(userId, targetUserId);
        for (FriendRequest r : requests) {
            if (r.getStatus() == 0) {
                if (r.getFromUserId().equals(userId)) {
                    return 2; // 已发送请求，等待对方确认
                } else {
                    return 3; // 对方发送了请求，等待我确认
                }
            }
        }
        return 0; // 可以添加好友
    }
}
