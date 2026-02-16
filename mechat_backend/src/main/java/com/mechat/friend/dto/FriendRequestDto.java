package com.mechat.friend.dto;

import lombok.Data;

@Data
public class FriendRequestDto {
    private Long toUserId;
    private String message;
}
