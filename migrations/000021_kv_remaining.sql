-- +goose Up
-- 增补 M1 其余聚合根表（v1.1）

CREATE TABLE IF NOT EXISTS okv.kv_kventry (
    id TEXT PRIMARY KEY,
    cacheKey TEXT NOT NULL,
    version BIGINT NOT NULL,
    namespaceId BIGINT NOT NULL,
    valueBytes BIGINT NOT NULL,
    blockCount BIGINT NOT NULL,
    checksum TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    writeTime TIMESTAMPTZ NOT NULL,
    lastHitTime TIMESTAMPTZ,
    hitCount BIGINT NOT NULL,
    modelTag TEXT,
    clientId BIGINT,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_valueblock (
    id TEXT PRIMARY KEY,
    blockIndex BIGINT NOT NULL,
    shardIndex BIGINT NOT NULL,
    entryId BIGINT NOT NULL,
    nodeId BIGINT NOT NULL,
    chunkOffset BIGINT NOT NULL,
    shardBytes BIGINT NOT NULL,
    shardChecksum TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_capacityquota (
    quotaNo TEXT PRIMARY KEY,
    subjectType VARCHAR(50) NOT NULL,
    subjectId TEXT NOT NULL,
    quotaGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    warnPercent NUMERIC(20,4) NOT NULL,
    effectiveTime TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_storagecluster (
    clusterNo TEXT PRIMARY KEY,
    clusterName TEXT NOT NULL,
    mgmtEndpoint TEXT NOT NULL,
    fsVersion TEXT NOT NULL,
    sdkVersion TEXT NOT NULL,
    nodeCount BIGINT NOT NULL,
    healthStatus VARCHAR(50) NOT NULL,
    lastProbeTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_storagenode (
    nodeNo TEXT PRIMARY KEY,
    nodeName TEXT NOT NULL,
    clusterId BIGINT NOT NULL,
    poolId BIGINT,
    mgmtIp TEXT NOT NULL,
    diskTotalGB NUMERIC(20,4) NOT NULL,
    diskFreeGB NUMERIC(20,4) NOT NULL,
    status VARCHAR(50) NOT NULL,
    lastHeartbeat TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_clientinstance (
    clientNo TEXT PRIMARY KEY,
    clientName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    channelId BIGINT NOT NULL,
    hostId TEXT NOT NULL,
    deviceIndex BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    lastHeartbeat TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_registeredbuffer (
    regNo TEXT PRIMARY KEY,
    clientId BIGINT NOT NULL,
    deviceAddr TEXT NOT NULL,
    rdmaAddr TEXT NOT NULL,
    lengthBytes BIGINT NOT NULL,
    lkey TEXT NOT NULL,
    rkey TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_perfsnapshot (
    snapNo TEXT PRIMARY KEY,
    subjectType VARCHAR(50) NOT NULL,
    subjectId TEXT NOT NULL,
    collectTime TIMESTAMPTZ NOT NULL,
    hitRateReq NUMERIC(20,4),
    hitRateByte NUMERIC(20,4),
    readGBps NUMERIC(20,4),
    writeGBps NUMERIC(20,4),
    readLatP50 NUMERIC(20,4),
    readLatP99 NUMERIC(20,4),
    writeBytes BIGINT,
    readBytes BIGINT,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_alarmrule (
    ruleNo TEXT PRIMARY KEY,
    ruleName TEXT NOT NULL,
    metricKey VARCHAR(50) NOT NULL,
    operator TEXT NOT NULL,
    threshold NUMERIC(20,4) NOT NULL,
    durationSec BIGINT NOT NULL,
    level VARCHAR(50) NOT NULL,
    enabled BOOLEAN NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_alarmevent (
    eventNo TEXT PRIMARY KEY,
    ruleId BIGINT NOT NULL,
    subjectId TEXT NOT NULL,
    triggerTime TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL,
    handler TEXT,
    handleTime TIMESTAMPTZ,
    handleNote TEXT,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_auditrecord (
    auditNo TEXT PRIMARY KEY,
    operator TEXT NOT NULL,
    actionType VARCHAR(50) NOT NULL,
    objectType TEXT NOT NULL,
    objectNo TEXT NOT NULL,
    actionTime TIMESTAMPTZ NOT NULL,
    changeDigest TEXT,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_approvalrecord (
    approvalNo TEXT PRIMARY KEY,
    approvalType VARCHAR(50) NOT NULL,
    bizNo TEXT NOT NULL,
    nodeSeq BIGINT NOT NULL,
    approverRole TEXT NOT NULL,
    result VARCHAR(50) NOT NULL,
    opinion TEXT,
    approveTime TIMESTAMPTZ NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_billingrule (
    billingNo TEXT PRIMARY KEY,
    billingName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    pricePerGBHour NUMERIC(20,4) NOT NULL,
    pricePerGB NUMERIC(20,4) NOT NULL,
    effectiveFrom DATE NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_usagerecord (
    usageNo TEXT PRIMARY KEY,
    tenantId BIGINT NOT NULL,
    nsId BIGINT NOT NULL,
    periodYm TEXT NOT NULL,
    capacityGBHour NUMERIC(20,4) NOT NULL,
    directTrafficGB NUMERIC(20,4) NOT NULL,
    fallbackTrafficGB NUMERIC(20,4),
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS okv.kv_bill (
    billNo TEXT PRIMARY KEY,
    tenantId BIGINT NOT NULL,
    periodYm TEXT NOT NULL,
    amount NUMERIC(20,4) NOT NULL,
    status VARCHAR(50) NOT NULL,
    issueTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(), 'YYYY-MM-DD HH24:MI:SS')
);

-- +goose Down
DROP TABLE IF EXISTS okv.kv_kventry;
DROP TABLE IF EXISTS okv.kv_valueblock;
DROP TABLE IF EXISTS okv.kv_capacityquota;
DROP TABLE IF EXISTS okv.kv_storagecluster;
DROP TABLE IF EXISTS okv.kv_storagenode;
DROP TABLE IF EXISTS okv.kv_clientinstance;
DROP TABLE IF EXISTS okv.kv_registeredbuffer;
DROP TABLE IF EXISTS okv.kv_perfsnapshot;
DROP TABLE IF EXISTS okv.kv_alarmrule;
DROP TABLE IF EXISTS okv.kv_alarmevent;
DROP TABLE IF EXISTS okv.kv_auditrecord;
DROP TABLE IF EXISTS okv.kv_approvalrecord;
DROP TABLE IF EXISTS okv.kv_billingrule;
DROP TABLE IF EXISTS okv.kv_usagerecord;
DROP TABLE IF EXISTS okv.kv_bill;