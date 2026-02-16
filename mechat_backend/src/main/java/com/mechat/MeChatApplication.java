package com.mechat;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class MeChatApplication {

    public static void main(String[] args) {
        SpringApplication.run(MeChatApplication.class, args);
    }
}
