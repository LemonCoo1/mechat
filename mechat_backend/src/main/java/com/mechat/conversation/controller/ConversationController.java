package com.mechat.conversation.controller;

import com.mechat.common.result.Result;
import com.mechat.conversation.dto.ConversationListDto;
import com.mechat.conversation.service.ConversationService;
import io.swagger.annotations.Api;
import io.swagger.annotations.ApiOperation;
import io.swagger.annotations.ApiParam;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 会话控制器
 * 
 * <p>提供会话管理的REST API接口，包括：</p>
 * <ul>
 *   <li>获取会话列表</li>
 *   <li>清除未读消息</li>
 *   <li>设置会话置顶/免打扰</li>
 *   <li>删除会话</li>
 *   <li>获取总未读数</li>
 * </ul>
 * 
 * <h3>API路径：</h3>
 * <ul>
 *   <li>GET /conversations - 获取会话列表</li>
 *   <li>POST /conversations/clear-unread - 清除未读</li>
 *   <li>PUT /conversations/{conversationId}/top - 设置置顶</li>
 *   <li>PUT /conversations/{conversationId}/mute - 设置免打扰</li>
 *   <li>DELETE /conversations/{conversationId} - 删除会话</li>
 *   <li>GET /conversations/unread-total - 获取总未读数</li>
 * </ul>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Slf4j
@Api(tags = "会话管理")
@RestController
@RequestMapping("/conversations")
@RequiredArgsConstructor
public class ConversationController {

    private final ConversationService conversationService;

    /**
     * 获取用户的会话列表
     * 
     * <p>返回用户的所有会话（不包含隐藏的），按置顶和更新时间排序</p>
     * 
     * @param userId 当前登录用户ID（通过JWT获取）
     * @return 会话列表
     */
    @ApiOperation("获取会话列表")
    @GetMapping
    public Result<List<ConversationListDto>> getConversationList(
            @AuthenticationPrincipal Long userId) {
        
        log.info("获取会话列表: userId={}", userId);
        
        List<ConversationListDto> conversations = conversationService.getConversationList(userId);
        
        log.info("会话列表查询成功: userId={}, count={}", userId, conversations.size());
        
        return Result.success(conversations);
    }

    /**
     * 清除会话的未读消息数
     * 
     * <p>将指定会话的未读消息数设置为0</p>
     * 
     * @param userId 当前登录用户ID
     * @param conversationId 会话ID
     * @return 操作结果
     */
    @ApiOperation("清除未读消息")
    @PostMapping("/clear-unread")
    public Result<Void> clearUnreadCount(
            @AuthenticationPrincipal Long userId,
            @ApiParam(value = "会话ID", required = true)
            @RequestParam String conversationId) {
        
        log.info("清除未读消息: userId={}, conversationId={}", userId, conversationId);
        
        boolean success = conversationService.clearUnreadCount(userId, conversationId);
        
        if (success) {
            log.info("清除未读消息成功: userId={}, conversationId={}", userId, conversationId);
            return Result.success(null);
        } else {
            log.warn("清除未读消息失败: userId={}, conversationId={}", userId, conversationId);
            return Result.error("会话不存在或操作失败");
        }
    }

    /**
     * 设置会话置顶状态
     * 
     * <p>置顶的会话会在列表顶部显示</p>
     * 
     * @param userId 当前登录用户ID
     * @param conversationId 会话ID
     * @param isTop 是否置顶
     * @return 操作结果
     */
    @ApiOperation("设置会话置顶")
    @PutMapping("/{conversationId}/top")
    public Result<Void> setTop(
            @AuthenticationPrincipal Long userId,
            @ApiParam(value = "会话ID", required = true)
            @PathVariable String conversationId,
            @ApiParam(value = "是否置顶", required = true)
            @RequestParam Boolean isTop) {
        
        log.info("设置会话置顶: userId={}, conversationId={}, isTop={}", 
                userId, conversationId, isTop);
        
        boolean success = conversationService.setTop(userId, conversationId, isTop);
        
        if (success) {
            log.info("设置会话置顶成功: userId={}, conversationId={}", userId, conversationId);
            return Result.success(null);
        } else {
            log.warn("设置会话置顶失败: userId={}, conversationId={}", userId, conversationId);
            return Result.error("会话不存在或操作失败");
        }
    }

    /**
     * 设置会话免打扰状态
     * 
     * <p>免打扰的会话不会推送消息通知</p>
     * 
     * @param userId 当前登录用户ID
     * @param conversationId 会话ID
     * @param isMute 是否免打扰
     * @return 操作结果
     */
    @ApiOperation("设置会话免打扰")
    @PutMapping("/{conversationId}/mute")
    public Result<Void> setMute(
            @AuthenticationPrincipal Long userId,
            @ApiParam(value = "会话ID", required = true)
            @PathVariable String conversationId,
            @ApiParam(value = "是否免打扰", required = true)
            @RequestParam Boolean isMute) {
        
        log.info("设置会话免打扰: userId={}, conversationId={}, isMute={}", 
                userId, conversationId, isMute);
        
        boolean success = conversationService.setMute(userId, conversationId, isMute);
        
        if (success) {
            log.info("设置会话免打扰成功: userId={}, conversationId={}", userId, conversationId);
            return Result.success(null);
        } else {
            log.warn("设置会话免打扰失败: userId={}, conversationId={}", userId, conversationId);
            return Result.error("会话不存在或操作失败");
        }
    }

    /**
     * 删除会话
     * 
     * <p>物理删除会话记录，不会删除消息记录</p>
     * 
     * @param userId 当前登录用户ID
     * @param conversationId 会话ID
     * @return 操作结果
     */
    @ApiOperation("删除会话")
    @DeleteMapping("/{conversationId}")
    public Result<Void> deleteConversation(
            @AuthenticationPrincipal Long userId,
            @ApiParam(value = "会话ID", required = true)
            @PathVariable String conversationId) {
        
        log.info("删除会话: userId={}, conversationId={}", userId, conversationId);
        
        boolean success = conversationService.deleteConversation(userId, conversationId);
        
        if (success) {
            log.info("删除会话成功: userId={}, conversationId={}", userId, conversationId);
            return Result.success(null);
        } else {
            log.warn("删除会话失败: userId={}, conversationId={}", userId, conversationId);
            return Result.error("会话不存在或操作失败");
        }
    }

    /**
     * 获取用户所有会话的总未读消息数
     * 
     * <p>统计用户所有会话的未读消息总数</p>
     * 
     * @param userId 当前登录用户ID
     * @return 总未读消息数
     */
    @ApiOperation("获取总未读消息数")
    @GetMapping("/unread-total")
    public Result<Map<String, Integer>> getTotalUnreadCount(
            @AuthenticationPrincipal Long userId) {
        
        log.info("获取总未读消息数: userId={}", userId);
        
        int totalUnread = conversationService.getTotalUnreadCount(userId);
        
        Map<String, Integer> result = new HashMap<>();
        result.put("totalUnread", totalUnread);
        
        log.info("总未读消息数查询成功: userId={}, totalUnread={}", userId, totalUnread);
        
        return Result.success(result);
    }

    /**
     * 获取单个会话详情
     * 
     * <p>获取指定会话的详细信息</p>
     * 
     * @param userId 当前登录用户ID
     * @param conversationId 会话ID
     * @return 会话详情
     */
    @ApiOperation("获取会话详情")
    @GetMapping("/{conversationId}")
    public Result<ConversationListDto> getConversation(
            @AuthenticationPrincipal Long userId,
            @ApiParam(value = "会话ID", required = true)
            @PathVariable String conversationId) {
        
        log.info("获取会话详情: userId={}, conversationId={}", userId, conversationId);
        
        // TODO: 实现单个会话查询
        // 这里暂时返回会话列表中的对应会话
        List<ConversationListDto> conversations = conversationService.getConversationList(userId);
        
        ConversationListDto conversation = conversations.stream()
                .filter(c -> c.getConversationId().equals(conversationId))
                .findFirst()
                .orElse(null);
        
        if (conversation != null) {
            log.info("会话详情查询成功: userId={}, conversationId={}", userId, conversationId);
            return Result.success(conversation);
        } else {
            log.warn("会话不存在: userId={}, conversationId={}", userId, conversationId);
            return Result.error("会话不存在");
        }
    }
}
