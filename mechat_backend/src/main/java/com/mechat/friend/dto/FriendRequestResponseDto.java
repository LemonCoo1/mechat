package com.mechat.friend.dto;

import com.mechat.friend.entity.FriendRequest;
import com.mechat.user.entity.User;
import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class FriendRequestResponseDto {
    private Long id;
    private Long fromUserId;
    private Long toUserId;
    private String message;
    private Integer status;
    private LocalDateTime createdAt;
    private UserInfo fromUser;

    @Data
    @Builder
    public static class UserInfo {
        private Long id;
        private String username;
        private String nickname;
        private String avatar;
    }

    public static FriendRequestResponseDto fromEntity(FriendRequest request, User user) {
        return FriendRequestResponseDto.builder()
                .id(request.getId())
                .fromUserId(request.getFromUserId())
                .toUserId(request.getToUserId())
                .message(request.getMessage())
                .status(request.getStatus())
                .createdAt(request.getCreatedAt())
                .fromUser(user != null ? UserInfo.builder()
                        .id(user.getId())
                        .username(user.getUsername())
                        .nickname(user.getNickname())
                        .avatar(user.getAvatar())
                        .build() : null)
                .build();
    }
}
