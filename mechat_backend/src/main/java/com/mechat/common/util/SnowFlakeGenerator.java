package com.mechat.common.util;

/**
 * 雪花ID生成器
 * 
 * <p>基于Twitter Snowflake算法生成唯一ID，特点：</p>
 * <ul>
 *   <li>64位长整型ID</li>
 *   <li>时间戳 + 数据中心ID + 工作机器ID + 序列号</li>
 *   <li>分布式系统唯一ID生成</li>
 *   <li>有序递增，利于索引</li>
 * </ul>
 * 
 * <h3>ID结构（64位）：</h3>
 * <pre>
 * 0 - 41位时间戳 - 5位数据中心ID - 5位工作机器ID - 12位序列号
 * </pre>
 * 
 * @author MeChat Team
 * @since 1.0.0
 */
public class SnowFlakeGenerator {

    /**
     * 序列号
     */
    private static long sequence = 0L;

    /**
     * 上一次时间戳
     */
    private static long lastTimestamp = -1L;

    /**
     * 工作进程ID位数
     */
    private static final long WORKER_ID_BITS = 5L;

    /**
     * 数据中心ID位数
     */
    private static final long DATACENTER_ID_BITS = 5L;

    /**
     * 工作进程ID最大值
     */
    private static final long MAX_WORKER_ID = ~(-1L << WORKER_ID_BITS);

    /**
     * 数据中心ID最大值
     */
    private static final long MAX_DATACENTER_ID = ~(-1L << DATACENTER_ID_BITS);

    /**
     * 序列号位数
     */
    private static final long SEQUENCE_BITS = 12L;

    /**
     * 工作进程ID左移位数
     */
    private static final long WORKER_ID_SHIFT = SEQUENCE_BITS;

    /**
     * 数据中心ID左移位数
     */
    private static final long DATACENTER_ID_SHIFT = SEQUENCE_BITS + WORKER_ID_BITS;

    /**
     * 时间戳左移位数
     */
    private static final long TIMESTAMP_LEFT_SHIFT = SEQUENCE_BITS + WORKER_ID_BITS + DATACENTER_ID_BITS;

    /**
     * 序列掩码
     */
    private static final long SEQUENCE_MASK = ~(-1L << SEQUENCE_BITS);

    /**
     * 工作进程ID（默认1，可配置）
     */
    private static long workerId;

    /**
     * 数据中心ID（默认1，可配置）
     */
    private static long datacenterId;

    /**
     * 起始时间戳（2021-01-01 00:00:00）
     */
    private static final long START_TIMESTAMP = 1609459200000L;

    /**
     * 初始化配置
     */
    static {
        workerId = 1L;
        datacenterId = 1L;
    }

    /**
     * 生成唯一ID（同步方法）
     * 
     * <p>线程安全的ID生成方法，支持高并发场景</p>
     * 
     * @return 雪花ID（64位长整型）
     * @throws RuntimeException 当时钟回退时抛出
     */
    public static synchronized long nextId() {
        long timestamp = System.currentTimeMillis();

        // 时钟回退检查
        if (timestamp < lastTimestamp) {
            throw new RuntimeException(
                String.format("Clock moved backwards. Refusing to generate id for %d milliseconds",
                    lastTimestamp - timestamp)
            );
        }

        // 同一毫秒内，序列号递增
        if (lastTimestamp == timestamp) {
            sequence = (sequence + 1) & SEQUENCE_MASK;
            // 序列号溢出，等待下一毫秒
            if (sequence == 0) {
                while (timestamp <= lastTimestamp) {
                    timestamp = System.currentTimeMillis();
                }
            }
        } else {
            // 不同毫秒，序列号重置为0
            sequence = 0L;
        }

        lastTimestamp = timestamp;

        // 组装ID：时间戳 | 数据中心ID | 工作机器ID | 序列号
        return ((timestamp - START_TIMESTAMP) << TIMESTAMP_LEFT_SHIFT)
                | (datacenterId << DATACENTER_ID_SHIFT)
                | (workerId << WORKER_ID_SHIFT)
                | sequence;
    }

    /**
     * 生成字符串格式的雪花ID
     * 
     * @return 雪花ID字符串
     */
    public static String nextIdStr() {
        return String.valueOf(nextId());
    }

    /**
     * 设置工作进程ID
     * 
     * @param workerId 工作进程ID（0-31）
     * @throws IllegalArgumentException 当ID超出范围时抛出
     */
    public static void setWorkerId(long workerId) {
        if (workerId > MAX_WORKER_ID || workerId < 0) {
            throw new IllegalArgumentException(
                String.format("worker Id can't be greater than %d or less than 0", MAX_WORKER_ID)
            );
        }
        SnowFlakeGenerator.workerId = workerId;
    }

    /**
     * 设置数据中心ID
     * 
     * @param datacenterId 数据中心ID（0-31）
     * @throws IllegalArgumentException 当ID超出范围时抛出
     */
    public static void setDatacenterId(long datacenterId) {
        if (datacenterId > MAX_DATACENTER_ID || datacenterId < 0) {
            throw new IllegalArgumentException(
                String.format("datacenter Id can't be greater than %d or less than 0", MAX_DATACENTER_ID)
            );
        }
        SnowFlakeGenerator.datacenterId = datacenterId;
    }
}
