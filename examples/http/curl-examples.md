# cURL examples

These commands use synthetic values and the illustrative `http://localhost:8080` base URL. Replace `TOKEN` with a non-production token appropriate to the documented OAuth scope.

```sh
BASE_URL=http://localhost:8080
TOKEN=synthetic-access-token
CORRELATION_ID=62db2067-bb2c-4f20-a8e4-cbf30e77939e
ORDER_ID=7643317e-0d58-4a4f-8b2e-77dce68c1031
DELIVERY_ID=9e33d4f4-7cf5-4c16-965f-63eac9895b93
ASSIGNMENT_ID=59f6871f-b22f-4c6e-8311-cf3a7812fca9
COURIER_ID=8826ea1b-47b3-4dc4-905c-9b27a47a0434
```

## Order creation

```sh
curl -i -X POST "$BASE_URL/v1/orders" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: 8d93eb5d-3a56-40af-8623-8014f33c038c" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: order-create-demo-20260808-01" -H "Content-Type: application/json" --data '{"customerId":"16ec3fd8-f70e-4592-a9ef-22106e5c4f4a","address":{"countryCode":"RU","region":"Moscow","city":"Moscow","streetLine1":"Tverskaya Street 12","postalCode":"125009"},"orderItems":[{"externalProductReference":"SKU-74291","displayDescription":"Wireless keyboard","quantity":1}],"fulfillmentAmount":{"amount":"6490.00","currency":"RUB"}}'
```

## Order retrieval and cancellation

```sh
curl -i "$BASE_URL/v1/orders/$ORDER_ID" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: 93659dd8-294f-4e04-8eed-f926c0c7fcc2" -H "X-Correlation-ID: $CORRELATION_ID"
curl -i -X POST "$BASE_URL/v1/orders/$ORDER_ID/cancellations" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: b0303c04-eada-43ab-8f87-aedbdd83f19e" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: order-cancel-demo-20260808-01" -H 'If-Match: "3"' -H "Content-Type: application/json" --data '{"reasonCategory":"CUSTOMER_REQUEST","explanation":"Delivery is no longer required"}'
```

## Delivery retrieval, Courier acceptance, status update, and confirmation

```sh
curl -i "$BASE_URL/v1/deliveries/$DELIVERY_ID" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: 76ea8ced-48da-4e40-8c08-f9366b128242" -H "X-Correlation-ID: $CORRELATION_ID"
curl -i -X POST "$BASE_URL/v1/assignments/$ASSIGNMENT_ID/acceptances" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: 8885726e-7931-4fa3-b6f2-e7cfd83c4276" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: assignment-accept-demo-20260808-01" -H 'If-Match: "1"' -H "Content-Type: application/json" --data "{\"courierId\":\"$COURIER_ID\"}"
curl -i -X POST "$BASE_URL/v1/deliveries/$DELIVERY_ID/handoffs" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: aa14328d-de0d-45f2-868a-75be77b2bb0a" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: delivery-handoff-demo-20260808-01" -H 'If-Match: "5"' -H "Content-Type: application/json" --data "{\"assignmentId\":\"$ASSIGNMENT_ID\",\"evidenceReference\":\"handoff-proof-20260808-1728\"}"
curl -i -X POST "$BASE_URL/v1/deliveries/$DELIVERY_ID/confirmations" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: ab04c209-a3ee-4476-890e-7c37b1e3721a" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: delivery-confirm-demo-20260808-01" -H 'If-Match: "6"' -H "Content-Type: application/json" --data '{"evidenceReference":"customer-confirmation-654821","reasonCategory":"CUSTOMER_CONFIRMED"}'
```

## Idempotency retry and concurrency conflict

Repeat the exact Order-creation command with the same `Idempotency-Key` to receive the original outcome without another business effect. To demonstrate stale optimistic concurrency, submit cancellation with an old ETag value:

```sh
curl -i -X POST "$BASE_URL/v1/orders/$ORDER_ID/cancellations" -H "Authorization: Bearer $TOKEN" -H "X-Request-ID: fea5eafa-6177-48a9-a3a7-b5ebdd5426c2" -H "X-Correlation-ID: $CORRELATION_ID" -H "Idempotency-Key: stale-cancel-demo-20260808-01" -H 'If-Match: "1"' -H "Content-Type: application/json" --data '{"reasonCategory":"CUSTOMER_REQUEST","explanation":"Synthetic stale-version example"}'
```

The contract response is `412 Precondition Failed` when the supplied version is stale. Actual results require a running implementation, which this repository does not provide.
