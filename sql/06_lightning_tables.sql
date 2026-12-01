-- Latest risk state per card. Enable a Lightning Table on this topic
-- (AWS cluster required) to serve it with low-latency lookups.
CREATE TABLE card_risk_profile (
  card_id         STRING,
  last_action     STRING,
  last_risk_score INT,
  last_reason     STRING,
  flagged_count   BIGINT,
  updated_at      TIMESTAMP_LTZ(3),
  PRIMARY KEY (card_id) NOT ENFORCED
) WITH ('changelog.mode' = 'upsert');

INSERT INTO card_risk_profile
SELECT
  card_id,
  LAST_VALUE(action),
  LAST_VALUE(risk_score),
  LAST_VALUE(reason),
  COUNT(*),
  MAX(decided_at)
FROM fraud_decisions
GROUP BY card_id;
