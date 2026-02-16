package com.mechat.group.controller;

import com.mechat.common.result.Result;
import com.mechat.group.entity.ChatGroup;
import com.mechat.group.entity.GroupMember;
import com.mechat.group.service.GroupService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Set;

/**
 * 群组控制器
 * <p>处理群组相关的HTTP请求</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@RestController
@RequestMapping("/groups")
@RequiredArgsConstructor
public class GroupController {

    private final GroupService groupService;

    /**
     * 创建群组
     *
     * @param userId 当前登录用户ID
     * @param groupName 群组名称
     * @param avatar 群组头像（可选）
     * @return 创建的群组信息
     * @apiNote 需要认证
     */
    @PostMapping
    public Result<ChatGroup> createGroup(@AuthenticationPrincipal Long userId,
                                          @RequestParam String groupName,
                                          @RequestParam(required = false) String avatar) {
        return Result.success(groupService.createGroup(userId, groupName, avatar));
    }

    /**
     * 创建群组并添加初始成员
     *
     * @param userId 当前登录用户ID
     * @param request 创建群组请求
     * @return 创建的群组信息
     * @apiNote 需要认证
     */
    @PostMapping("/with-members")
    public Result<ChatGroup> createGroupWithMembers(@AuthenticationPrincipal Long userId,
                                                     @RequestBody CreateGroupRequest request) {
        return Result.success(groupService.createGroupWithMembers(
                userId,
                request.getName(),
                request.getAvatar(),
                request.getMemberIds()
        ));
    }

    /**
     * 获取群组详情
     *
     * @param groupId 群组ID
     * @return 群组信息
     * @apiNote 需要认证
     */
    @GetMapping("/{groupId}")
    public Result<ChatGroup> getGroup(@PathVariable Long groupId) {
        ChatGroup group = groupService.getGroup(groupId);
        if (group == null) {
            return Result.error(404, "群组不存在");
        }
        return Result.success(group);
    }

    /**
     * 获取群组成员列表
     *
     * @param groupId 群组ID
     * @return 群成员列表
     * @apiNote 需要认证
     */
    @GetMapping("/{groupId}/members")
    public Result<List<GroupMember>> getGroupMembers(@PathVariable Long groupId) {
        return Result.success(groupService.getGroupMembersDetail(groupId));
    }

    /**
     * 获取用户所在的所有群组ID
     *
     * @param userId 用户ID
     * @return 群组ID集合
     * @apiNote 需要认证
     */
    @GetMapping("/user/{userId}")
    public Result<Set<Long>> getUserGroups(@PathVariable Long userId) {
        return Result.success(groupService.getUserGroups(userId));
    }

    /**
     * 获取用户所在的所有群组详情
     *
     * @param userId 用户ID
     * @return 群组列表
     * @apiNote 需要认证
     */
    @GetMapping("/user/{userId}/detail")
    public Result<List<ChatGroup>> getUserGroupsDetail(@PathVariable Long userId) {
        return Result.success(groupService.getUserGroupsDetail(userId));
    }

    /**
     * 添加群成员
     *
     * @param userId 当前登录用户ID（必须为群主或管理员）
     * @param groupId 群组ID
     * @param addUserId 被添加的用户ID
     * @return 操作结果
     * @apiNote 需要认证
     */
    @PostMapping("/{groupId}/members/{userId}")
    public Result<Void> addMember(@AuthenticationPrincipal Long userId,
                                   @PathVariable Long groupId,
                                   @PathVariable Long addUserId) {
        groupService.addMember(groupId, addUserId, userId);
        return Result.success();
    }

    /**
     * 移除群成员
     *
     * @param userId 当前登录用户ID
     * @param groupId 群组ID
     * @param removeUserId 被移除的用户ID
     * @return 操作结果
     * @apiNote 需要认证
     */
    @DeleteMapping("/{groupId}/members/{userId}")
    public Result<Void> removeMember(@AuthenticationPrincipal Long userId,
                                      @PathVariable Long groupId,
                                      @PathVariable Long removeUserId) {
        groupService.removeMember(groupId, removeUserId, userId);
        return Result.success();
    }

    /**
     * 解散群组
     *
     * @param userId 当前登录用户ID
     * @param groupId 群组ID
     * @return 操作结果
     * @apiNote 需要认证
     */
    @DeleteMapping("/{groupId}")
    public Result<Void> disbandGroup(@AuthenticationPrincipal Long userId,
                                      @PathVariable Long groupId) {
        groupService.disbandGroup(groupId, userId);
        return Result.success();
    }
}

/**
 * 创建群组请求体
 */
@lombok.Data
class CreateGroupRequest {
    private String name;
    private String avatar;
    private List<Long> memberIds;
}
