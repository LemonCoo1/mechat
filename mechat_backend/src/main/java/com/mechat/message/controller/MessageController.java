package com.mechat.message.controller;

import com.mechat.common.result.Result;
import com.mechat.message.entity.ChatMessage;
import com.mechat.message.entity.GroupMessage;
import com.mechat.message.service.MessageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 消息控制器
 * <p>处理消息查询相关的HTTP请求</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@RestController
@RequestMapping("/messages")
@RequiredArgsConstructor
public class MessageController {

    /**
     * 消息服务
     */
    private final MessageService messageService;

    /**
     * 获取私聊历史消息
     *
     * 支持两种 conversationId 格式：
     * - 数字格式（兼容旧版）：直接作为 conversationId 查询
     * - 字符串格式（新版）：格式为 "1_minId_maxId"，解析出两个用户ID后查询
     *
     * @param conversationId 会话ID（支持数字或字符串格式）
     * @param limit 查询数量限制
     * @return 消息列表
     * @apiNote 需要认证
     */
    @GetMapping("/chat/{conversationId}")
    public Result<List<ChatMessage>> getChatHistory(@PathVariable String conversationId,
                                                      @RequestParam(defaultValue = "50") Integer limit) {
        // 尝试解析 conversationId
        // 格式1: 数字（兼容旧版）- 直接查询
        // 格式2: "1_minId_maxId" - 解析出两个用户ID
        try {
            // 尝试解析为字符串格式的会话ID
            String[] parts = conversationId.split("_");
            if (parts.length == 3) {
                // 新格式: "type_id1_id2"
                Long userId1 = Long.parseLong(parts[1]);
                Long userId2 = Long.parseLong(parts[2]);
                log.debug("查询私聊消息: userId1={}, userId2={}, limit={}", userId1, userId2, limit);
                return Result.success(messageService.getChatHistoryByUserIds(userId1, userId2, limit));
            }

            // 尝试解析为数字（兼容旧版）
            Long numericId = Long.parseLong(conversationId);
            return Result.success(messageService.getChatHistory(numericId, limit));
        } catch (NumberFormatException e) {
            log.warn("无效的会话ID格式: {}", conversationId);
            return Result.success(List.of());
        }
    }

    /**
     * 获取指定时间之前的私聊历史消息
     *
     * @param conversationId 会话ID（支持数字或字符串格式）
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     * @apiNote 需要认证
     */
    @GetMapping("/chat/{conversationId}/before")
    public Result<List<ChatMessage>> getChatHistoryBefore(@PathVariable String conversationId,
                                                            @RequestParam String beforeTime,
                                                            @RequestParam(defaultValue = "50") Integer limit) {
        try {
            String[] parts = conversationId.split("_");
            if (parts.length == 3) {
                Long userId1 = Long.parseLong(parts[1]);
                Long userId2 = Long.parseLong(parts[2]);
                return Result.success(messageService.getChatHistoryByUserIdsBefore(
                        userId1, userId2, LocalDateTime.parse(beforeTime), limit));
            }

            Long numericId = Long.parseLong(conversationId);
            return Result.success(messageService.getChatHistoryBefore(numericId,
                    LocalDateTime.parse(beforeTime), limit));
        } catch (NumberFormatException e) {
            log.warn("无效的会话ID格式: {}", conversationId);
            return Result.success(List.of());
        }
    }

    /**
     * 获取群聊历史消息
     *
     * @param groupId 群组ID
     * @param limit 查询数量限制
     * @return 消息列表
     * @apiNote 需要认证
     */
    @GetMapping("/group/{groupId}")
    public Result<List<GroupMessage>> getGroupHistory(@PathVariable Long groupId,
                                                         @RequestParam(defaultValue = "50") Integer limit) {
        return Result.success(messageService.getGroupHistory(groupId, limit));
    }

    /**
     * 获取指定时间之前的群聊历史消息
     *
     * @param groupId 群组ID
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     * @apiNote 需要认证
     */
    @GetMapping("/group/{groupId}/before")
    public Result<List<GroupMessage>> getGroupHistoryBefore(@PathVariable Long groupId,
                                                              @RequestParam String beforeTime,
                                                              @RequestParam(defaultValue = "50") Integer limit) {
        return Result.success(messageService.getGroupHistoryBefore(groupId,
                LocalDateTime.parse(beforeTime), limit));
    }
}
