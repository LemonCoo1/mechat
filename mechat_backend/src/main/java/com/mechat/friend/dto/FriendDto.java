package com.mechat.friend.dto;

import com.mechat.friend.entity.Friendship;
import com.mechat.user.entity.User;
import lombok.Builder;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@Builder
public class FriendDto {
    private Long id;
    private Long userId;
    private Long friendId;
    private String remark;
    private UserInfo user;

    @Data
    @Builder
    public static class UserInfo {
        private Long id;
        private String username;
        private String nickname;
        private String avatar;
        private String phone;
    }

    public static FriendDto fromEntity(Friendship friendship, User user) {
        return FriendDto.builder()
                .id(friendship.getId())
                .userId(friendship.getUserId())
                .friendId(friendship.getFriendId())
                .remark(friendship.getRemark())
                .user(user != null ? UserInfo.builder()
                        .id(user.getId())
                        .username(user.getUsername())
                        .nickname(user.getNickname())
                        .avatar(user.getAvatar())
                        .phone(user.getPhone())
                        .build() : null)
                .build();
    }
}
