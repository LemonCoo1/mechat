package com.mechat.websocket.dto;

import lombok.Data;

import java.util.Map;

@Data
public class WebSocketMessage {
    private String type;
    private Long fromUserId;
    private Long toUserId;
    private Long groupId;
    private Long targetId;
    private MessageContent content;
    private AckInfo ack;
    private Long timestamp;

    @Data
    public static class MessageContent {
        private Integer msgType;
        private String text;
        private String image;
        private String voice;
        private String video;
        private String file;
        private Map<String, Object> extra;
    }

    @Data
    public static class AckInfo {
        private Long targetMsgId;
        private Integer ackType;
    }
}
