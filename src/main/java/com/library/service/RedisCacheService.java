package com.library.service;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import redis.clients.jedis.Jedis;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.ObjectInputStream;
import java.io.ObjectOutputStream;
import java.io.Serializable;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.Callable;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicLong;

@Service
public class RedisCacheService {
    @Value("${redis.enabled:false}")
    private boolean configuredEnabled;
    @Value("${redis.host:127.0.0.1}")
    private String host;
    @Value("${redis.port:6379}")
    private int port;
    @Value("${redis.password:}")
    private String password;
    @Value("${redis.database:0}")
    private int database;
    @Value("${redis.timeoutMs:1500}")
    private int timeoutMs;
    @Value("${redis.defaultTtlSeconds:300}")
    private int defaultTtlSeconds;

    private volatile Boolean runtimeEnabled;
    private volatile String lastError = "";
    private final Map<String, CacheEntry> localCache = new ConcurrentHashMap<>();
    private final AtomicLong hits = new AtomicLong();
    private final AtomicLong misses = new AtomicLong();

    public boolean isEnabled() {
        return runtimeEnabled == null ? configuredEnabled : runtimeEnabled;
    }

    public void setEnabled(boolean enabled) {
        runtimeEnabled = enabled;
        clearLocal();
    }

    public <T extends Serializable> T getOrLoad(String key, Callable<T> loader) {
        if (!isEnabled()) {
            return call(loader);
        }
        T value = read(key);
        if (value != null) {
            hits.incrementAndGet();
            return value;
        }
        misses.incrementAndGet();
        value = call(loader);
        if (value != null) {
            put(key, value, defaultTtlSeconds);
        }
        return value;
    }

    public void invalidate(String key) {
        localCache.remove(key);
        if (!isEnabled()) {
            return;
        }
        try (Jedis jedis = createJedis()) {
            jedis.del(key.getBytes(StandardCharsets.UTF_8));
            forgetError();
        } catch (Exception e) {
            remember(e);
        }
    }

    public void invalidatePrefix(String prefix) {
        for (String key : localCache.keySet()) {
            if (key.startsWith(prefix)) {
                localCache.remove(key);
            }
        }
        if (!isEnabled()) {
            return;
        }
        try (Jedis jedis = createJedis()) {
            Set<String> keys = jedis.keys(prefix + "*");
            if (!keys.isEmpty()) {
                jedis.del(keys.toArray(new String[0]));
            }
            forgetError();
        } catch (Exception e) {
            remember(e);
        }
    }

    public Map<String, Object> status() {
        Map<String, Object> m = new HashMap<>();
        m.put("enabled", isEnabled());
        m.put("host", host);
        m.put("port", port);
        m.put("mode", pingRedis() ? "redis" : (isEnabled() ? "local-fallback" : "off"));
        m.put("localSize", localCache.size());
        m.put("hits", hits.get());
        m.put("misses", misses.get());
        m.put("lastError", lastError);
        return m;
    }

    public void clearLocal() {
        localCache.clear();
        hits.set(0);
        misses.set(0);
    }

    @SuppressWarnings("unchecked")
    private <T extends Serializable> T read(String key) {
        CacheEntry local = localCache.get(key);
        if (local != null && !local.expired()) {
            return (T) local.value;
        }
        if (local != null) {
            localCache.remove(key);
        }
        try (Jedis jedis = createJedis()) {
            byte[] bytes = jedis.get(key.getBytes(StandardCharsets.UTF_8));
            forgetError();
            if (bytes == null) {
                return null;
            }
            T value = (T) deserialize(bytes);
            localCache.put(key, new CacheEntry(value, System.currentTimeMillis() + defaultTtlSeconds * 1000L));
            return value;
        } catch (Exception e) {
            remember(e);
            return null;
        }
    }

    private void put(String key, Serializable value, int ttlSeconds) {
        long expireAt = System.currentTimeMillis() + ttlSeconds * 1000L;
        localCache.put(key, new CacheEntry(value, expireAt));
        try (Jedis jedis = createJedis()) {
            jedis.setex(key.getBytes(StandardCharsets.UTF_8), ttlSeconds, serialize(value));
            forgetError();
        } catch (Exception e) {
            remember(e);
        }
    }

    private Jedis createJedis() {
        Jedis jedis = new Jedis(host, port, timeoutMs);
        if (password != null && !password.trim().isEmpty()) {
            jedis.auth(password.trim());
        }
        if (database > 0) {
            jedis.select(database);
        }
        return jedis;
    }

    private boolean pingRedis() {
        if (!isEnabled()) {
            return false;
        }
        try (Jedis jedis = createJedis()) {
            boolean ok = "PONG".equalsIgnoreCase(jedis.ping());
            if (ok) {
                forgetError();
            }
            return ok;
        } catch (Exception e) {
            remember(e);
            return false;
        }
    }

    private <T> T call(Callable<T> loader) {
        try {
            return loader.call();
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
    }

    private byte[] serialize(Serializable value) throws Exception {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        ObjectOutputStream oos = new ObjectOutputStream(out);
        oos.writeObject(value);
        oos.close();
        return out.toByteArray();
    }

    private Object deserialize(byte[] bytes) throws Exception {
        ObjectInputStream in = new ObjectInputStream(new ByteArrayInputStream(bytes));
        Object value = in.readObject();
        in.close();
        return value;
    }

    private void remember(Exception e) {
        lastError = e.getClass().getSimpleName() + ": " + e.getMessage();
    }

    private void forgetError() {
        lastError = "";
    }

    private static class CacheEntry {
        final Serializable value;
        final long expireAt;

        CacheEntry(Serializable value, long expireAt) {
            this.value = value;
            this.expireAt = expireAt;
        }

        boolean expired() {
            return System.currentTimeMillis() > expireAt;
        }
    }
}
