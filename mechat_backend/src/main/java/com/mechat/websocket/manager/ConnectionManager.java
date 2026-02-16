package com.mechat.websocket.manager;

import io.netty.channel.Channel;
import io.netty.util.AttributeKey;
import io.netty.channel.ChannelHandlerContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Component;

import java.time.Duration;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

@Slf4j
@Component
@RequiredArgsConstructor
public class ConnectionManager {

    public static final AttributeKey<Long> USER_ID_KEY = AttributeKey.valueOf("userId");

    private final RedisTemplate<String, Object> redisTemplate;

    private final ConcurrentHashMap<Long, Channel> localConnections = new ConcurrentHashMap<>();
    private final ConcurrentHashMap<Channel, Long> channelToUser = new ConcurrentHashMap<>();

    @Value("${server.id}")
    private String serverId;

    public void online(Long userId, Channel channel) {
        localConnections.put(userId, channel);
        channelToUser.put(channel, userId);

        String key = "online:" + userId;
        Map<String, Object> info = new HashMap<>();
        info.put("serverId", serverId);
        info.put("lastTime", System.currentTimeMillis());
        redisTemplate.opsForHash().putAll(key, info);
        redisTemplate.expire(key, Duration.ofSeconds(30));

        redisTemplate.opsForSet().add("online:server:" + serverId, userId);

        log.info("用户上线: userId={}", userId);
    }

    public void offline(Long userId) {
        Channel channel = localConnections.remove(userId);
        if (channel != null) {
            channelToUser.remove(channel);
        }

        redisTemplate.delete("online:" + userId);
        redisTemplate.opsForSet().remove("online:server:" + serverId, userId);

        log.info("用户下线: userId={}", userId);
    }

    public Channel getChannel(Long userId) {
        Channel channel = localConnections.get(userId);
        if (channel != null && channel.isActive()) {
            return channel;
        }

        Map<Object, Object> info = redisTemplate.opsForHash().entries("online:" + userId);
        if (info.isEmpty()) {
            return null;
        }

        String remoteServerId = (String) info.get("serverId");
        if (serverId.equals(remoteServerId)) {
            return null;
        }

        return null;
    }

    public Long getUserId(Channel channel) {
        return channelToUser.get(channel);
    }

    public long getOnlineCount() {
        Set<Object> users = redisTemplate.opsForSet().members("online:server:" + serverId);
        return users != null ? users.size() : 0;
    }

    public void sendToUser(Long userId, Object msg) {
        Channel channel = getChannel(userId);
        if (channel != null && channel.isActive()) {
            channel.writeAndFlush(msg);
        }
    }

    public void broadcast(Object msg) {
        localConnections.values().forEach(channel -> {
            if (channel.isActive()) {
                channel.writeAndFlush(msg);
            }
        });
    }

    public Set<Long> getGroupMembers(Long groupId) {
        String key = "group:members:" + groupId;
        Set<Object> members = redisTemplate.opsForSet().members(key);
        if (members == null || members.isEmpty()) {
            return Set.of();
        }
        return members.stream()
                .map(obj -> ((Number) obj).longValue())
                .collect(java.util.stream.Collectors.toSet());
    }

    public void addGroupMember(Long groupId, Long userId) {
        String key = "group:members:" + groupId;
        redisTemplate.opsForSet().add(key, userId);
    }

    public void removeGroupMember(Long groupId, Long userId) {
        String key = "group:members:" + groupId;
        redisTemplate.opsForSet().remove(key, userId);
    }
}
