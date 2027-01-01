-- +goose Up
SET search_path TO okv;

-- opic-kv 业务表（由 M1 对象模型自动生成）
CREATE TABLE IF NOT EXISTS kv_tenant (
    tenantNo TEXT PRIMARY KEY,
    tenantName TEXT NOT NULL,
    billingMode VARCHAR(50) NOT NULL,
    contactName TEXT,
    contactPhone TEXT,
    status VARCHAR(50) NOT NULL,
    defaultQuotaGB NUMERIC(20,4),
    openTime TIMESTAMPTZ,
    remark TEXT,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_kvnamespace (
    nsNo TEXT PRIMARY KEY,
    nsName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    poolId BIGINT NOT NULL,
    policyId BIGINT,
    status VARCHAR(50) NOT NULL,
    quotaGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    entryCount BIGINT NOT NULL,
    createTime TIMESTAMPTZ NOT NULL,
    suspendTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_kventry (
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
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_valueblock (
    id TEXT PRIMARY KEY,
    blockIndex BIGINT NOT NULL,
    shardIndex BIGINT NOT NULL,
    entryId BIGINT NOT NULL,
    nodeId BIGINT NOT NULL,
    chunkOffset BIGINT NOT NULL,
    shardBytes BIGINT NOT NULL,
    shardChecksum TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_lifecyclepolicy (
    policyNo TEXT PRIMARY KEY,
    policyName TEXT NOT NULL,
    ttlSeconds BIGINT NOT NULL,
    minRetainSeconds BIGINT NOT NULL,
    evictPriority VARCHAR(50) NOT NULL,
    enabled BOOLEAN NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_capacityquota (
    quotaNo TEXT PRIMARY KEY,
    subjectType VARCHAR(50) NOT NULL,
    subjectId TEXT NOT NULL,
    quotaGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    warnPercent NUMERIC(20,4) NOT NULL,
    effectiveTime TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_storagepool (
    poolNo TEXT PRIMARY KEY,
    poolName TEXT NOT NULL,
    clusterId BIGINT NOT NULL,
    ecScheme TEXT NOT NULL,
    blockSizeMB BIGINT NOT NULL,
    totalGB NUMERIC(20,4) NOT NULL,
    usedGB NUMERIC(20,4) NOT NULL,
    defaultPolicyId BIGINT,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_storagecluster (
    clusterNo TEXT PRIMARY KEY,
    clusterName TEXT NOT NULL,
    mgmtEndpoint TEXT NOT NULL,
    fsVersion TEXT NOT NULL,
    sdkVersion TEXT NOT NULL,
    nodeCount BIGINT NOT NULL,
    healthStatus VARCHAR(50) NOT NULL,
    lastProbeTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_storagenode (
    nodeNo TEXT PRIMARY KEY,
    nodeName TEXT NOT NULL,
    clusterId BIGINT NOT NULL,
    poolId BIGINT,
    mgmtIp TEXT NOT NULL,
    diskTotalGB NUMERIC(20,4) NOT NULL,
    diskFreeGB NUMERIC(20,4) NOT NULL,
    status VARCHAR(50) NOT NULL,
    lastHeartbeat TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_computechannel (
    channelNo TEXT PRIMARY KEY,
    vendor VARCHAR(50) NOT NULL,
    cardModel TEXT NOT NULL,
    pathType VARCHAR(50) NOT NULL,
    probeResult VARCHAR(50) NOT NULL,
    bwGBps NUMERIC(20,4),
    visibilityOk BOOLEAN NOT NULL,
    status VARCHAR(50) NOT NULL,
    probeTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_clientinstance (
    clientNo TEXT PRIMARY KEY,
    clientName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    channelId BIGINT NOT NULL,
    hostId TEXT NOT NULL,
    deviceIndex BIGINT NOT NULL,
    status VARCHAR(50) NOT NULL,
    lastHeartbeat TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_registeredbuffer (
    regNo TEXT PRIMARY KEY,
    clientId BIGINT NOT NULL,
    deviceAddr TEXT NOT NULL,
    rdmaAddr TEXT NOT NULL,
    lengthBytes BIGINT NOT NULL,
    lkey TEXT NOT NULL,
    rkey TEXT NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_perfsnapshot (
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
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_alarmrule (
    ruleNo TEXT PRIMARY KEY,
    ruleName TEXT NOT NULL,
    metricKey VARCHAR(50) NOT NULL,
    operator TEXT NOT NULL,
    threshold NUMERIC(20,4) NOT NULL,
    durationSec BIGINT NOT NULL,
    level VARCHAR(50) NOT NULL,
    enabled BOOLEAN NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_alarmevent (
    eventNo TEXT PRIMARY KEY,
    ruleId BIGINT NOT NULL,
    subjectId TEXT NOT NULL,
    triggerTime TIMESTAMPTZ NOT NULL,
    status VARCHAR(50) NOT NULL,
    handler TEXT,
    handleTime TIMESTAMPTZ,
    handleNote TEXT,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_auditrecord (
    auditNo TEXT PRIMARY KEY,
    operator TEXT NOT NULL,
    actionType VARCHAR(50) NOT NULL,
    objectType TEXT NOT NULL,
    objectNo TEXT NOT NULL,
    actionTime TIMESTAMPTZ NOT NULL,
    changeDigest TEXT,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_approvalrecord (
    approvalNo TEXT PRIMARY KEY,
    approvalType VARCHAR(50) NOT NULL,
    bizNo TEXT NOT NULL,
    nodeSeq BIGINT NOT NULL,
    approverRole TEXT NOT NULL,
    result VARCHAR(50) NOT NULL,
    opinion TEXT,
    approveTime TIMESTAMPTZ NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_billingrule (
    billingNo TEXT PRIMARY KEY,
    billingName TEXT NOT NULL,
    tenantId BIGINT NOT NULL,
    pricePerGBHour NUMERIC(20,4) NOT NULL,
    pricePerGB NUMERIC(20,4) NOT NULL,
    effectiveFrom DATE NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_usagerecord (
    usageNo TEXT PRIMARY KEY,
    tenantId BIGINT NOT NULL,
    nsId BIGINT NOT NULL,
    periodYm TEXT NOT NULL,
    capacityGBHour NUMERIC(20,4) NOT NULL,
    directTrafficGB NUMERIC(20,4) NOT NULL,
    fallbackTrafficGB NUMERIC(20,4),
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

CREATE TABLE IF NOT EXISTS kv_bill (
    billNo TEXT PRIMARY KEY,
    tenantId BIGINT NOT NULL,
    periodYm TEXT NOT NULL,
    amount NUMERIC(20,4) NOT NULL,
    status VARCHAR(50) NOT NULL,
    issueTime TIMESTAMPTZ,
    created_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS'),
    updated_at TEXT DEFAULT to_char(now(),'YYYY-MM-DD HH24:MI:SS')
);

-- +goose Down
DROP TABLE IF EXISTS kv_tenant;
DROP TABLE IF EXISTS kv_kvnamespace;
DROP TABLE IF EXISTS kv_kventry;
DROP TABLE IF EXISTS kv_valueblock;
DROP TABLE IF EXISTS kv_lifecyclepolicy;
DROP TABLE IF EXISTS kv_capacityquota;
DROP TABLE IF EXISTS kv_storagepool;
DROP TABLE IF EXISTS kv_storagecluster;
DROP TABLE IF EXISTS kv_storagenode;
DROP TABLE IF EXISTS kv_computechannel;
DROP TABLE IF EXISTS kv_clientinstance;
DROP TABLE IF EXISTS kv_registeredbuffer;
DROP TABLE IF EXISTS kv_perfsnapshot;
DROP TABLE IF EXISTS kv_alarmrule;
DROP TABLE IF EXISTS kv_alarmevent;
DROP TABLE IF EXISTS kv_auditrecord;
DROP TABLE IF EXISTS kv_approvalrecord;
DROP TABLE IF EXISTS kv_billingrule;
DROP TABLE IF EXISTS kv_usagerecord;
DROP TABLE IF EXISTS kv_bill;