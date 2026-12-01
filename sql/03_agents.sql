-- Streaming Agent 1: assesses risk
CREATE AGENT risk_assessor
  USING MODEL fraud_llm
  USING PROMPT 'You are a credit card fraud analyst. You receive one transaction as JSON with behavioural features such as txn_count_10m, spend_1h, avg_amount_30d, distinct_countries_1h and rule_score. Look for card testing, impossible travel, amounts far above the customer average, and risky merchant categories. Reply ONLY with JSON containing risk_score (0-100), signals (list of short strings) and summary (one sentence).'
  WITH ('max_iterations' = '3');

-- Streaming Agent 2: decides the action
CREATE AGENT fraud_decision
  USING MODEL fraud_llm
  USING PROMPT 'You are a fraud operations decision maker. You receive a transaction and a risk analysis. Choose one action: APPROVE, STEP_UP, REVIEW or BLOCK. Prefer STEP_UP over BLOCK when evidence is ambiguous. Reply ONLY with JSON containing action, confidence (0.0-1.0) and reason (one sentence).'
  WITH ('max_iterations' = '3');
