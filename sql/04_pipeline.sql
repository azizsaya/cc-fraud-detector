-- Main continuous pipeline (single statement, no views).
-- Note: all OVER aggregates must share the same window in Flink.
-- 1) features per card  2) rules triage  3) agent: assess  4) agent: decide
INSERT INTO fraud_decisions
WITH features AS (
  SELECT
    transaction_id, card_id, amount, merchant_category, country, home_country, event_time,
    COUNT(*) OVER (PARTITION BY card_id ORDER BY event_time
      RANGE BETWEEN INTERVAL '1' HOUR PRECEDING AND CURRENT ROW) AS txn_count_1h,
    SUM(amount) OVER (PARTITION BY card_id ORDER BY event_time
      RANGE BETWEEN INTERVAL '1' HOUR PRECEDING AND CURRENT ROW) AS spend_1h,
    AVG(amount) OVER (PARTITION BY card_id ORDER BY event_time
      RANGE BETWEEN INTERVAL '1' HOUR PRECEDING AND CURRENT ROW) AS avg_amount_1h,
    SUM(CASE WHEN country <> home_country THEN 1 ELSE 0 END) OVER (PARTITION BY card_id ORDER BY event_time
      RANGE BETWEEN INTERVAL '1' HOUR PRECEDING AND CURRENT ROW) AS foreign_txn_1h
  FROM transactions
),
suspicious AS (
  SELECT * FROM (
    SELECT *,
      CASE WHEN txn_count_1h >= 5 THEN 2 ELSE 0 END
      + CASE WHEN country <> home_country THEN 2 ELSE 0 END
      + CASE WHEN foreign_txn_1h >= 2 THEN 1 ELSE 0 END
      + CASE WHEN merchant_category IN ('CRYPTO','GIFT_CARDS','WIRE') THEN 1 ELSE 0 END AS rule_score
    FROM features
  ) WHERE rule_score >= 2
),
assessed AS (
  SELECT s.*, a.response AS risk_analysis
  FROM suspicious AS s,
    LATERAL TABLE(AI_RUN_AGENT(
      'risk_assessor',
      CONCAT('{"transaction_id":"', s.transaction_id,
             '","amount":', CAST(s.amount AS STRING),
             ',"merchant_category":"', s.merchant_category,
             '","country":"', s.country,
             '","home_country":"', s.home_country,
             '","txn_count_1h":', CAST(s.txn_count_1h AS STRING),
             ',"spend_1h":', CAST(s.spend_1h AS STRING),
             ',"avg_amount_1h":', CAST(s.avg_amount_1h AS STRING),
             ',"foreign_txn_1h":', CAST(s.foreign_txn_1h AS STRING),
             ',"rule_score":', CAST(s.rule_score AS STRING), '}'),
      s.transaction_id)
    ) AS a(status, response)
)
SELECT
  t.transaction_id, t.card_id, t.amount, t.country, t.rule_score,
  CAST(JSON_VALUE(t.risk_analysis, '$.risk_score') AS INT),
  JSON_VALUE(t.risk_analysis, '$.summary'),
  JSON_VALUE(d.response, '$.action'),
  CAST(JSON_VALUE(d.response, '$.confidence') AS DOUBLE),
  JSON_VALUE(d.response, '$.reason'),
  t.event_time
FROM assessed AS t,
  LATERAL TABLE(AI_RUN_AGENT(
    'fraud_decision',
    CONCAT('{"transaction_id":"', t.transaction_id,
           '","amount":', CAST(t.amount AS STRING),
           ',"country":"', t.country,
           '","risk_analysis":', t.risk_analysis, '}'),
    t.transaction_id)
  ) AS d(status, response);
