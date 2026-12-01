-- Managed Model Inference: no API key needed.
-- Run SHOW MODELS to see what your region offers.
CREATE MODEL fraud_llm
INPUT (prompt STRING)
OUTPUT (response STRING)
WITH (
  'provider' = 'confluent',
  'task' = 'text_generation',
  'confluent.model' = 'anthropic.claude-haiku-4-5'
);
