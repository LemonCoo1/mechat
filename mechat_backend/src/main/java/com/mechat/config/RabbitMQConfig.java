package com.mechat.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.rabbit.connection.ConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.amqp.support.converter.Jackson2JsonMessageConverter;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * RabbitMQ 配置类
 * 
 * <p>配置消息队列、交换机、绑定关系等</p>
 * 
 * @author MeChat Team
 * @since 1.0.0
 */
@Configuration
public class RabbitMQConfig {

    @Value("${spring.rabbitmq.host}")
    private String host;

    public static final String MESSAGE_DIRECT = "message.direct";
    public static final String MESSAGE_FANOUT = "message.fanout";
    public static final String MESSAGE_TOPIC = "message.topic";
    public static final String MSG_PUSH_QUEUE = "msg.push";
    public static final String MSG_OFFLINE_QUEUE = "msg.offline";
    public static final String MSG_GROUP_QUEUE = "msg.group";

    @Bean
    public DirectExchange messageDirectExchange() {
        return new DirectExchange(MESSAGE_DIRECT, true, false);
    }

    @Bean
    public FanoutExchange messageFanoutExchange() {
        return new FanoutExchange(MESSAGE_FANOUT, true, false);
    }

    @Bean
    public TopicExchange messageTopicExchange() {
        return new TopicExchange(MESSAGE_TOPIC, true, false);
    }

    @Bean
    public Queue msgPushQueue() {
        return new Queue(MSG_PUSH_QUEUE, true);
    }

    @Bean
    public Queue msgOfflineQueue() {
        return new Queue(MSG_OFFLINE_QUEUE, true);
    }

    @Bean
    public Queue msgGroupQueue() {
        return new Queue(MSG_GROUP_QUEUE, true);
    }

    @Bean
    public Binding msgPushBinding() {
        return BindingBuilder.bind(msgPushQueue()).to(messageDirectExchange()).with("push");
    }

    @Bean
    public Binding msgOfflineBinding() {
        return BindingBuilder.bind(msgOfflineQueue()).to(messageFanoutExchange());
    }

    @Bean
    public Binding msgGroupBinding() {
        return BindingBuilder.bind(msgGroupQueue()).to(messageTopicExchange()).with("group.#");
    }

    @Bean
    public MessageConverter jsonMessageConverter() {
        return new Jackson2JsonMessageConverter();
    }

    @Bean
    public RabbitTemplate rabbitTemplate(ConnectionFactory connectionFactory) {
        RabbitTemplate template = new RabbitTemplate(connectionFactory);
        template.setMessageConverter(jsonMessageConverter());
        return template;
    }
}
