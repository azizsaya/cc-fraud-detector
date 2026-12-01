"""Generates card transactions (normal + 3 fraud patterns) into the Kafka topic `transactions`.

pip install confluent-kafka
Set BOOTSTRAP, API_KEY, API_SECRET from your Confluent Cloud cluster.
Note: if the topic uses Schema Registry, switch to the JSON Schema serializer;
the plain-JSON topic below works with a JSON-format table.
"""
import json, random, time, uuid
from datetime import datetime, timezone
from confluent_kafka import Producer

BOOTSTRAP, API_KEY, API_SECRET = "<bootstrap>", "<key>", "<secret>"
producer = Producer({
    "bootstrap.servers": BOOTSTRAP,
    "security.protocol": "SASL_SSL",
    "sasl.mechanisms": "PLAIN",
    "sasl.username": API_KEY,
    "sasl.password": API_SECRET,
})

CARDS = [{"card_id": f"card_{i}", "customer_id": f"cust_{i}",
          "home_country": random.choice(["IN", "IN", "US", "GB"])} for i in range(50)]
MERCHANTS = [("BigBazaar", "GROCERY"), ("Swiggy", "FOOD"), ("Uber", "TRAVEL"),
             ("Amazon", "RETAIL"), ("Shell", "FUEL")]

def txn(card, amount, merchant, category, country=None, channel="POS"):
    return {
        "transaction_id": str(uuid.uuid4()),
        "card_id": card["card_id"], "customer_id": card["customer_id"],
        "amount": round(amount, 2), "currency": "USD",
        "merchant": merchant, "merchant_category": category,
        "country": country or card["home_country"], "channel": channel,
        "home_country": card["home_country"],
        "event_time": datetime.now(timezone.utc).isoformat(),
    }

def send(t):
    producer.produce("transactions", key=t["card_id"], value=json.dumps(t))
    producer.poll(0)

def normal():
    m, c = random.choice(MERCHANTS)
    send(txn(random.choice(CARDS), random.uniform(5, 120), m, c))

def card_testing():          # burst of tiny online charges
    card = random.choice(CARDS)
    for _ in range(8):
        send(txn(card, random.uniform(0.5, 3), "TestShop", "RETAIL", channel="ONLINE"))
        time.sleep(0.2)

def impossible_travel():     # same card, two countries within minutes
    card = random.choice(CARDS)
    send(txn(card, 80, "Starbucks", "FOOD"))
    send(txn(card, 1500, "LuxWatch", "RETAIL", country="BR", channel="ONLINE"))
    send(txn(card, 900, "CryptoX", "CRYPTO", country="RU", channel="ONLINE"))

def big_spike():             # amount far above normal, risky category
    send(txn(random.choice(CARDS), random.uniform(3000, 9000), "GiftHub", "GIFT_CARDS", channel="ONLINE"))

if __name__ == "__main__":
    while True:
        r = random.random()
        if r < 0.90: normal()
        elif r < 0.94: card_testing()
        elif r < 0.97: impossible_travel()
        else: big_spike()
        time.sleep(0.3)
