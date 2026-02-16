package com.mechat.websocket.manager;

import com.corundumstudio.socketio.SocketIOClient;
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
public class SocketIOConnectionManager {

    private final RedisTemplate<String, Object> redisTemplate;

    private final ConcurrentHashMap<Long, SocketIOClient> localConnections = new ConcurrentHashMap<>();

    @Value("${server.id}")
    private String serverId;

    public void online(Long userId, SocketIOClient client) {
        localConnections.put(userId, client);
        client.set("userId", userId);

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
        localConnections.remove(userId);

        redisTemplate.delete("online:" + userId);
        redisTemplate.opsForSet().remove("online:server:" + serverId, userId);

        log.info("用户下线: userId={}", userId);
    }

    public SocketIOClient getClient(Long userId) {
        return localConnections.get(userId);
    }

    public long getOnlineCount() {
        Set<Object> users = redisTemplate.opsForSet().members("online:server:" + serverId);
        return users != null ? users.size() : 0;
    }

    public void sendToUser(Long userId, String event, Object data) {
        SocketIOClient client = getClient(userId);
        if (client != null) {
            client.sendEvent(event, data);
        }
    }

    public void sendToRoom(String room, String event, Object data) {
        localConnections.values().forEach(client -> {
            if (client.getAllRooms().contains(room)) {
                client.sendEvent(event, data);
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
