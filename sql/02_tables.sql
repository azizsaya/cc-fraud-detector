-- Input stream of card transactions
CREATE TABLE transactions (
  transaction_id    STRING,
  card_id           STRING,
  customer_id       STRING,
  amount            DOUBLE,
  currency          STRING,
  merchant          STRING,
  merchant_category STRING,
  country           STRING,
  channel           STRING,   -- POS, ONLINE, ATM
  home_country      STRING,
  event_time        TIMESTAMP_LTZ(3),
  WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
);

-- Output: one row per flagged transaction, with the agents' decision
CREATE TABLE fraud_decisions (
  transaction_id STRING,
  card_id        STRING,
  amount         DOUBLE,
  country        STRING,
  rule_score     INT,
  risk_score     INT,
  risk_summary   STRING,
  action         STRING,
  confidence     DOUBLE,
  reason         STRING,
  decided_at     TIMESTAMP_LTZ(3)
);
