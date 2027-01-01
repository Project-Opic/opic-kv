-- +goose Up
-- 创建中心专属 schema（OPIC-DB-SCHEMA-01）
CREATE SCHEMA IF NOT EXISTS okv;

-- opic-kv 业务表（由 M1 对象模型自动生成）
CREATE TABLE IF NOT EXISTS okv.kv_tenant (
    tenantNo TEXT PRIMARY KEY,
    tenantName TEXT NOT NULL,
    billingMode VARCHAR(50) NOT NULL,
    contactName TEXT,
    contactPhone TEXT,
    status VARCHAR(50) NOT NULL,
    defaultQuotaGB NUMERIC(20,4),
    openTime TIMESTAMPTZ,
    remark TEXT,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

-- 简化：v1 只建核心 5 张表，其余后续迭代
CREATE TABLE IF NOT EXISTS okv.kv_kvnamespace (
    nsNo TEXT PRIMARY KEY,
    nsName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    poolId BIGINT,
    policyId BIGINT,
    status VARCHAR(50) NOT NULL,
    quotaGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    entryCount BIGINT NOT NULL,
    createTime TIMESTAMPTZ,
    suspendTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_lifecyclepolicy (
    policyNo TEXT PRIMARY KEY,
    policyName TEXT NOT NULL,
    ttlSeconds BIGINT NOT NULL,
    minRetainSeconds BIGINT NOT NULL,
    evictPriority VARCHAR(50) NOT NULL,
    enabled BOOLEAN NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_storagepool (
    poolNo TEXT PRIMARY KEY,
    poolName TEXT NOT NULL,
    clusterId BIGINT,
    ecScheme VARCHAR(10) NOT NULL,
    blockSizeMB BIGINT NOT NULL,
    totalGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    defaultPolicyId BIGINT,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_computechannel (
    channelNo TEXT PRIMARY KEY,
    vendor VARCHAR(50) NOT NULL,
    cardModel VARCHAR(100) NOT NULL,
    pathType VARCHAR(50) NOT NULL,
    probeResult VARCHAR(50) NOT NULL,
    bwGBps NUMERIC(20,4),
    visibilityOk BOOLEAN NOT NULL,
    status VARCHAR(50) NOT NULL,
    probeTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

-- +goose Down
DROP TABLE IF EXISTS okv.kv_computechannel;
DROP TABLE IF EXISTS okv.kv_storagepool;
DROP TABLE IF EXISTS okv.kv_lifecyclepolicy;
DROP TABLE IF EXISTS okv.kv_kvnamespace;
DROP TABLE IF EXISTS okv.kv_tenant;
DROP SCHEMA IF EXISTS okv;
