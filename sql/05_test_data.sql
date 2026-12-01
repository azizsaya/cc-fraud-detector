-- Fraud scenarios (run each INSERT as its own statement)
INSERT INTO transactions VALUES
('t1','card_1','cust_1',  40.0,'USD','Swiggy','FOOD','IN','POS','IN', CURRENT_TIMESTAMP),
('t2','card_1','cust_1',1500.0,'USD','LuxWatch','RETAIL','BR','ONLINE','IN', CURRENT_TIMESTAMP),
('t3','card_1','cust_1', 900.0,'USD','CryptoX','CRYPTO','RU','ONLINE','IN', CURRENT_TIMESTAMP),
('t4','card_2','cust_2',6000.0,'USD','GiftHub','GIFT_CARDS','US','ONLINE','IN', CURRENT_TIMESTAMP);

-- Later timestamps push the watermark forward so windowed results are emitted
INSERT INTO transactions VALUES
('t5','card_3','cust_3', 12.0,'USD','Uber','TRAVEL','IN','POS','IN', CURRENT_TIMESTAMP + INTERVAL '1' MINUTE),
('t6','card_4','cust_4', 15.0,'USD','Shell','FUEL','IN','POS','IN', CURRENT_TIMESTAMP + INTERVAL '2' MINUTE),
('t7','card_5','cust_5', 20.0,'USD','Amazon','RETAIL','IN','POS','IN', CURRENT_TIMESTAMP + INTERVAL '3' MINUTE);

-- Check results
-- SELECT * FROM fraud_decisions;
