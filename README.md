# Real-time credit card fraud detection with Confluent Streaming Agents

Card transactions stream into Kafka. Flink SQL computes per-card behavioural
features, a rules score filters suspicious traffic, and two chained
**Streaming Agents** assess risk and decide an action (APPROVE / STEP_UP /
REVIEW / BLOCK). The latest risk state per card is kept in `card_risk_profile`
and served through a **Lightning Table**.

```
transactions -> Flink features -> rules triage -> risk_assessor agent
             -> fraud_decision agent -> fraud_decisions -> card_risk_profile -> Lightning Table
```

## Run order (Confluent Cloud Flink SQL workspace)
Run each file's statements one at a time, in order:

1. `sql/01_model.sql`      – managed LLM (Managed Model Inference, no API key)
2. `sql/02_tables.sql`     – input and output tables
3. `sql/03_agents.sql`     – the two Streaming Agents
4. `sql/04_pipeline.sql`   – continuous pipeline (leave running)
5. `sql/05_test_data.sql`  – sample fraud scenarios, then `SELECT * FROM fraud_decisions;`
6. `sql/06_lightning_tables.sql` – state table, then enable a Lightning Table on the `card_risk_profile` topic in the console

Verify with `SHOW MODELS;`, `SHOW AGENTS;`, `SHOW TABLES;`.

## Notes
- Lightning Tables need an AWS cluster in a supported region.
- `tools/producer.py` generates continuous traffic; the topic format must match
  the table's format (Avro/Schema Registry by default), so it needs adapting.
- Flink requires every OVER aggregate in a query to use the same window, which
  is why all features use a 1-hour window.
