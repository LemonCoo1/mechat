package com.mechat.group.service;

import com.mechat.common.util.SnowFlakeGenerator;
import com.mechat.group.entity.ChatGroup;
import com.mechat.group.entity.GroupMember;
import com.mechat.group.repository.ChatGroupMapper;
import com.mechat.group.repository.GroupMemberMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Random;
import java.util.Set;

/**
 * 群组服务
 * <p>提供群组创建、成员管理、解散等功能</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class GroupService {

    /**
     * 群组数据访问层
     */
    private final ChatGroupMapper chatGroupMapper;

    /**
     * 群成员数据访问层
     */
    private final GroupMemberMapper groupMemberMapper;

    /**
     * 创建群组
     *
     * @param ownerId 群主用户ID
     * @param groupName 群组名称
     * @param avatar 群组头像
     * @return 创建的群组信息
     */
    @Transactional
    public ChatGroup createGroup(Long ownerId, String groupName, String avatar) {
        return createGroupWithMembers(ownerId, groupName, avatar, null);
    }

    /**
     * 创建群组并添加初始成员
     *
     * @param ownerId 群主用户ID
     * @param groupName 群组名称
     * @param avatar 群组头像
     * @param memberIds 初始成员ID列表（不包含群主）
     * @return 创建的群组信息
     */
    @Transactional
    public ChatGroup createGroupWithMembers(Long ownerId, String groupName, String avatar, List<Long> memberIds) {
        String groupNo = generateGroupNo();

        int initialMemberCount = 1;
        if (memberIds != null && !memberIds.isEmpty()) {
            initialMemberCount += memberIds.size();
        }

        ChatGroup group = ChatGroup.builder()
                .groupNo(groupNo)
                .groupName(groupName)
                .groupAvatar(avatar)
                .ownerId(ownerId)
                .groupType(1)
                .maxMembers(500)
                .memberCount(initialMemberCount)
                .joinType(1)
                .inviteConfirm(1)
                .status(1)
                .build();

        chatGroupMapper.insert(group);

        GroupMember ownerMember = GroupMember.builder()
                .groupId(group.getId())
                .userId(ownerId)
                .role(1)
                .joinType(1)
                .mute(0)
                .build();

        groupMemberMapper.insert(ownerMember);

        if (memberIds != null && !memberIds.isEmpty()) {
            for (Long memberId : memberIds) {
                if (!memberId.equals(ownerId)) {
                    GroupMember member = GroupMember.builder()
                            .groupId(group.getId())
                            .userId(memberId)
                            .role(3)
                            .joinType(2)
                            .inviterId(ownerId)
                            .mute(0)
                            .build();
                    groupMemberMapper.insert(member);
                }
            }
        }

        log.info("创建群组: groupId={}, ownerId={}, memberCount={}", group.getId(), ownerId, initialMemberCount);

        return group;
    }

    /**
     * 解散群组
     *
     * @param groupId 群组ID
     * @param userId 操作用户ID
     * @throws RuntimeException 当群组不存在或非群主操作时抛出
     */
    @Transactional
    public void disbandGroup(Long groupId, Long userId) {
        ChatGroup group = chatGroupMapper.selectById(groupId);
        if (group == null) {
            throw new RuntimeException("群组不存在");
        }

        if (!group.getOwnerId().equals(userId)) {
            throw new RuntimeException("只有群主可以解散群组");
        }

        group.setStatus(0);
        chatGroupMapper.updateById(group);

        groupMemberMapper.deleteByGroupId(groupId);
        log.info("解散群组: groupId={}", groupId);
    }

    /**
     * 添加群成员
     *
     * @param groupId 群组ID
     * @param userId 用户ID
     * @param inviterId 邀请人ID
     * @throws RuntimeException 当用户已是成员时抛出
     */
    @Transactional
    public void addMember(Long groupId, Long userId, Long inviterId) {
        if (groupMemberMapper.findByGroupAndUser(groupId, userId) != null) {
            throw new RuntimeException("已经是群成员");
        }

        GroupMember member = GroupMember.builder()
                .groupId(groupId)
                .userId(userId)
                .role(3)
                .joinType(2)
                .inviterId(inviterId)
                .mute(0)
                .build();

        groupMemberMapper.insert(member);
        chatGroupMapper.incrementMemberCount(groupId);

        log.info("添加群成员: groupId={}, userId={}", groupId, userId);
    }

    /**
     * 移除群成员
     *
     * @param groupId 群组ID
     * @param userId 被移除的用户ID
     * @param operatorId 操作用户ID
     * @throws RuntimeException 当无权限、成员不存在或移除群主时抛出
     */
    @Transactional
    public void removeMember(Long groupId, Long userId, Long operatorId) {
        GroupMember operator = groupMemberMapper.findByGroupAndUser(groupId, operatorId);
        if (operator == null || operator.getRole() > 2) {
            throw new RuntimeException("无权限移除成员");
        }

        GroupMember target = groupMemberMapper.findByGroupAndUser(groupId, userId);
        if (target == null) {
            throw new RuntimeException("成员不存在");
        }

        if (target.getRole() == 1) {
            throw new RuntimeException("不能移除群主");
        }

        groupMemberMapper.deleteByGroupAndUser(groupId, userId);
        chatGroupMapper.decrementMemberCount(groupId);

        log.info("移除群成员: groupId={}, userId={}", groupId, userId);
    }

    /**
     * 获取群组成员ID集合
     *
     * @param groupId 群组ID
     * @return 成员ID集合
     */
    public Set<Long> getGroupMembers(Long groupId) {
        return groupMemberMapper.findUserIdsByGroupId(groupId);
    }

    /**
     * 获取群成员详细信息
     *
     * @param groupId 群组ID
     * @return 群成员列表
     */
    public List<GroupMember> getGroupMembersDetail(Long groupId) {
        return groupMemberMapper.findByGroupId(groupId);
    }

    /**
     * 获取用户所在的所有群组ID
     *
     * @param userId 用户ID
     * @return 群组ID集合
     */
    public Set<Long> getUserGroups(Long userId) {
        return groupMemberMapper.findGroupIdsByUserId(userId);
    }

    /**
     * 获取用户所在的所有群组详情
     *
     * @param userId 用户ID
     * @return 群组列表
     */
    public List<ChatGroup> getUserGroupsDetail(Long userId) {
        Set<Long> groupIds = groupMemberMapper.findGroupIdsByUserId(userId);
        if (groupIds == null || groupIds.isEmpty()) {
            return List.of();
        }
        return chatGroupMapper.findByIds(groupIds);
    }

    /**
     * 获取群组信息
     *
     * @param groupId 群组ID
     * @return 群组信息
     */
    public ChatGroup getGroup(Long groupId) {
        return chatGroupMapper.findById(groupId);
    }

    /**
     * 生成随机群组编号
     *
     * @return 8位随机数字
     */
    private String generateGroupNo() {
        Random random = new Random();
        StringBuilder sb = new StringBuilder();
        sb.append("10");
        for (int i = 0; i < 8; i++) {
            sb.append(random.nextInt(10));
        }
        return sb.toString();
    }
}
