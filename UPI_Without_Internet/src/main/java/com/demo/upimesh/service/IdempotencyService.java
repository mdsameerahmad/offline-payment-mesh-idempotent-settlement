package com.demo.upimesh.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.redis.core.StringRedisTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.time.Instant;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

/**
 * In-memory idempotency cache. In production this would be Redis with SETNX +
 * TTL — exactly the same semantics, just distributed across instances.
 *
 * The contract:
 *   - claim(hash) returns true on first call, false on every call after that
 *     (within the TTL window)
 *   - the operation is atomic — even if 100 threads call claim(hash) at the
 *     same instant, exactly one returns true
 *
 * This is what kills the "three bridges deliver simultaneously" problem.
 * ConcurrentHashMap.putIfAbsent is the JVM-local equivalent of Redis SETNX.
 */
@Service
public class IdempotencyService {
    private static final String KEY_PREFIX = "upimesh:idempotency:";

    private final StringRedisTemplate redisTemplate;
    private final Map<String, Instant> localFallback = new ConcurrentHashMap<>();

    @Value("${upi.mesh.idempotency-ttl-seconds:86400}")
    private long ttlSeconds;

    public IdempotencyService(StringRedisTemplate redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    /**
     * Try to claim a hash. Returns true if this caller is the first; false if
     * someone else already claimed it (i.e. the packet is a duplicate).
     */
    public boolean claim(String packetHash) {
        try {
            Boolean claimed = redisTemplate.opsForValue().setIfAbsent(
                    KEY_PREFIX + packetHash,
                    "1",
                    Duration.ofSeconds(ttlSeconds)
            );
            return Boolean.TRUE.equals(claimed);
        } catch (Exception ex) {
            Instant prev = localFallback.putIfAbsent(packetHash, Instant.now());
            return prev == null;
        }
    }

    public int size() {
        try {
            Set<String> keys = redisTemplate.keys(KEY_PREFIX + "*");
            return keys == null ? 0 : keys.size();
        } catch (Exception ex) {
            return localFallback.size();
        }
    }

    /** Test/demo helper. */
    public void clear() {
        try {
            Set<String> keys = redisTemplate.keys(KEY_PREFIX + "*");
            if (keys != null && !keys.isEmpty()) {
                redisTemplate.delete(keys);
            }
        } catch (Exception ignored) {
            // noop
        }
        localFallback.clear();
    }

    @Scheduled(fixedDelay = 60_000)
    public void evictFallbackExpired() {
        Instant cutoff = Instant.now().minusSeconds(ttlSeconds);
        localFallback.entrySet().removeIf(entry -> entry.getValue().isBefore(cutoff));
    }
}
