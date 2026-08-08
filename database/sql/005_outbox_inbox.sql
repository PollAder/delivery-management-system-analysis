BEGIN;

CREATE TABLE order_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_order_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE order_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE order_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_order_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE order_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE order_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE order_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE payment_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_payment_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE payment_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE payment_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_payment_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE payment_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE payment_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE payment_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE warehouse_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_warehouse_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE warehouse_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE warehouse_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_warehouse_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE warehouse_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE warehouse_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE warehouse_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE delivery_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_delivery_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE delivery_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE delivery_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_delivery_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE delivery_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE delivery_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE delivery_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE courier_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_courier_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE courier_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE courier_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_courier_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE courier_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE courier_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE courier_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE assignment_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_assignment_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE assignment_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE assignment_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_assignment_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE assignment_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE assignment_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE assignment_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE notification_adapter_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_notification_adapter_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE notification_adapter_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE notification_adapter_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_notification_adapter_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE notification_adapter_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE notification_adapter_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE notification_adapter_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';

CREATE TABLE map_adapter_service.idempotency_records (
    id uuid PRIMARY KEY,
    idempotency_key varchar(128) NOT NULL,
    operation_scope varchar(128) NOT NULL,
    actor_scope varchar(200) NOT NULL,
    request_hash char(64) NOT NULL,
    response_status integer,
    response_payload jsonb,
    response_reference varchar(500),
    processing_state varchar(32) NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    expires_at timestamptz NOT NULL,
    completed_at timestamptz,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL,
    CONSTRAINT uq_map_adapter_service_idempotency_scope UNIQUE (actor_scope, operation_scope, idempotency_key)
);

CREATE TABLE map_adapter_service.outbox_events (
    event_id uuid PRIMARY KEY,
    aggregate_type varchar(64) NOT NULL,
    aggregate_id uuid NOT NULL,
    event_type varchar(128) NOT NULL,
    event_version varchar(16) NOT NULL,
    payload jsonb NOT NULL,
    headers jsonb NOT NULL,
    correlation_id uuid NOT NULL,
    causation_id uuid NOT NULL,
    occurred_at timestamptz NOT NULL,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    published_at timestamptz,
    retry_count integer NOT NULL DEFAULT 0,
    status varchar(32) NOT NULL DEFAULT 'PENDING',
    last_error varchar(1000)
);

CREATE TABLE map_adapter_service.inbox_events (
    id uuid PRIMARY KEY,
    event_id uuid NOT NULL,
    consumer_name varchar(128) NOT NULL,
    message_type varchar(128) NOT NULL,
    received_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    processed_at timestamptz,
    processing_status varchar(32) NOT NULL DEFAULT 'RECEIVED',
    retry_count integer NOT NULL DEFAULT 0,
    last_error varchar(1000),
    payload_hash char(64) NOT NULL,
    correlation_id uuid NOT NULL,
    CONSTRAINT uq_map_adapter_service_inbox_event_consumer UNIQUE (event_id, consumer_name)
);

COMMENT ON TABLE map_adapter_service.idempotency_records IS 'Service-local REST command deduplication and original-outcome persistence under BR-009.';
COMMENT ON TABLE map_adapter_service.outbox_events IS 'Service-local transactional outbox; at-least-once publication only.';
COMMENT ON TABLE map_adapter_service.inbox_events IS 'Service-local consumer inbox; deduplicates at-least-once delivery by event and logical consumer.';


ALTER TABLE order_service.idempotency_records
    ADD CONSTRAINT ck_order_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_order_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_order_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_order_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_order_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_order_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE order_service.outbox_events
    ADD CONSTRAINT ck_order_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_order_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_order_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_order_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_order_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_order_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_order_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE order_service.inbox_events
    ADD CONSTRAINT ck_order_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_order_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_order_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_order_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_order_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE payment_service.idempotency_records
    ADD CONSTRAINT ck_payment_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_payment_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_payment_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_payment_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_payment_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_payment_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE payment_service.outbox_events
    ADD CONSTRAINT ck_payment_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_payment_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_payment_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_payment_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_payment_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_payment_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_payment_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE payment_service.inbox_events
    ADD CONSTRAINT ck_payment_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_payment_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_payment_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_payment_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_payment_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE warehouse_service.idempotency_records
    ADD CONSTRAINT ck_warehouse_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_warehouse_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_warehouse_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_warehouse_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_warehouse_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_warehouse_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE warehouse_service.outbox_events
    ADD CONSTRAINT ck_warehouse_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_warehouse_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_warehouse_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_warehouse_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_warehouse_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_warehouse_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_warehouse_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE warehouse_service.inbox_events
    ADD CONSTRAINT ck_warehouse_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_warehouse_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_warehouse_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_warehouse_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_warehouse_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE delivery_service.idempotency_records
    ADD CONSTRAINT ck_delivery_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_delivery_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_delivery_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_delivery_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_delivery_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_delivery_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE delivery_service.outbox_events
    ADD CONSTRAINT ck_delivery_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_delivery_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_delivery_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_delivery_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_delivery_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_delivery_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_delivery_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE delivery_service.inbox_events
    ADD CONSTRAINT ck_delivery_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_delivery_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_delivery_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_delivery_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_delivery_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE courier_service.idempotency_records
    ADD CONSTRAINT ck_courier_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_courier_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_courier_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_courier_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_courier_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_courier_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE courier_service.outbox_events
    ADD CONSTRAINT ck_courier_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_courier_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_courier_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_courier_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_courier_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_courier_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_courier_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE courier_service.inbox_events
    ADD CONSTRAINT ck_courier_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_courier_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_courier_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_courier_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_courier_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE assignment_service.idempotency_records
    ADD CONSTRAINT ck_assignment_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_assignment_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_assignment_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_assignment_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_assignment_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_assignment_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE assignment_service.outbox_events
    ADD CONSTRAINT ck_assignment_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_assignment_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_assignment_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_assignment_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_assignment_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_assignment_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_assignment_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE assignment_service.inbox_events
    ADD CONSTRAINT ck_assignment_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_assignment_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_assignment_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_assignment_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_assignment_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE notification_adapter_service.idempotency_records
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_notification_adapter_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE notification_adapter_service.outbox_events
    ADD CONSTRAINT ck_notification_adapter_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_notification_adapter_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE notification_adapter_service.inbox_events
    ADD CONSTRAINT ck_notification_adapter_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_notification_adapter_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_notification_adapter_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_notification_adapter_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_notification_adapter_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));

ALTER TABLE map_adapter_service.idempotency_records
    ADD CONSTRAINT ck_map_adapter_service_idempotency_key CHECK (idempotency_key ~ '^[A-Za-z0-9._:-]{16,128}$'),
    ADD CONSTRAINT ck_map_adapter_service_idempotency_hash CHECK (request_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_map_adapter_service_idempotency_response CHECK (response_status IS NULL OR response_status BETWEEN 100 AND 599),
    ADD CONSTRAINT ck_map_adapter_service_idempotency_state CHECK (processing_state IN ('PROCESSING', 'COMPLETED', 'FAILED')),
    ADD CONSTRAINT ck_map_adapter_service_idempotency_time CHECK (expires_at > created_at AND (completed_at IS NULL OR completed_at >= created_at)),
    ADD CONSTRAINT ck_map_adapter_service_idempotency_outcome CHECK (processing_state <> 'COMPLETED' OR (response_status IS NOT NULL AND (response_payload IS NOT NULL OR response_reference IS NOT NULL)));

ALTER TABLE map_adapter_service.outbox_events
    ADD CONSTRAINT ck_map_adapter_service_outbox_version CHECK (event_version ~ '^[1-9][0-9]*\.[0-9]+$'),
    ADD CONSTRAINT ck_map_adapter_service_outbox_payload CHECK (jsonb_typeof(payload) = 'object'),
    ADD CONSTRAINT ck_map_adapter_service_outbox_headers CHECK (jsonb_typeof(headers) = 'object'),
    ADD CONSTRAINT ck_map_adapter_service_outbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_map_adapter_service_outbox_status CHECK (status IN ('PENDING', 'PUBLISHING', 'PUBLISHED', 'FAILED')),
    ADD CONSTRAINT ck_map_adapter_service_outbox_time CHECK (created_at >= occurred_at AND (published_at IS NULL OR published_at >= created_at)),
    ADD CONSTRAINT ck_map_adapter_service_outbox_published CHECK ((status = 'PUBLISHED') = (published_at IS NOT NULL));

ALTER TABLE map_adapter_service.inbox_events
    ADD CONSTRAINT ck_map_adapter_service_inbox_hash CHECK (payload_hash ~ '^[0-9a-f]{64}$'),
    ADD CONSTRAINT ck_map_adapter_service_inbox_retry CHECK (retry_count >= 0),
    ADD CONSTRAINT ck_map_adapter_service_inbox_status CHECK (processing_status IN ('RECEIVED', 'PROCESSING', 'PROCESSED', 'FAILED', 'DEAD_LETTERED')),
    ADD CONSTRAINT ck_map_adapter_service_inbox_time CHECK (processed_at IS NULL OR processed_at >= received_at),
    ADD CONSTRAINT ck_map_adapter_service_inbox_processed CHECK ((processing_status = 'PROCESSED') = (processed_at IS NOT NULL));


-- Cross-cutting indexes live with their tables so numbered migrations execute in order.
CREATE INDEX ix_order_idempotency_expiry ON order_service.idempotency_records (expires_at, id);
CREATE INDEX ix_order_idempotency_correlation ON order_service.idempotency_records (correlation_id);
CREATE INDEX ix_order_outbox_poll ON order_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_order_outbox_aggregate ON order_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_order_outbox_correlation ON order_service.outbox_events (correlation_id);
CREATE INDEX ix_order_inbox_processing ON order_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_order_inbox_correlation ON order_service.inbox_events (correlation_id);
CREATE INDEX ix_payment_idempotency_expiry ON payment_service.idempotency_records (expires_at, id);
CREATE INDEX ix_payment_idempotency_correlation ON payment_service.idempotency_records (correlation_id);
CREATE INDEX ix_payment_outbox_poll ON payment_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_payment_outbox_aggregate ON payment_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_payment_outbox_correlation ON payment_service.outbox_events (correlation_id);
CREATE INDEX ix_payment_inbox_processing ON payment_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_payment_inbox_correlation ON payment_service.inbox_events (correlation_id);
CREATE INDEX ix_warehouse_idempotency_expiry ON warehouse_service.idempotency_records (expires_at, id);
CREATE INDEX ix_warehouse_idempotency_correlation ON warehouse_service.idempotency_records (correlation_id);
CREATE INDEX ix_warehouse_outbox_poll ON warehouse_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_warehouse_outbox_aggregate ON warehouse_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_warehouse_outbox_correlation ON warehouse_service.outbox_events (correlation_id);
CREATE INDEX ix_warehouse_inbox_processing ON warehouse_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_warehouse_inbox_correlation ON warehouse_service.inbox_events (correlation_id);
CREATE INDEX ix_delivery_idempotency_expiry ON delivery_service.idempotency_records (expires_at, id);
CREATE INDEX ix_delivery_idempotency_correlation ON delivery_service.idempotency_records (correlation_id);
CREATE INDEX ix_delivery_outbox_poll ON delivery_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_delivery_outbox_aggregate ON delivery_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_delivery_outbox_correlation ON delivery_service.outbox_events (correlation_id);
CREATE INDEX ix_delivery_inbox_processing ON delivery_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_delivery_inbox_correlation ON delivery_service.inbox_events (correlation_id);
CREATE INDEX ix_courier_idempotency_expiry ON courier_service.idempotency_records (expires_at, id);
CREATE INDEX ix_courier_idempotency_correlation ON courier_service.idempotency_records (correlation_id);
CREATE INDEX ix_courier_outbox_poll ON courier_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_courier_outbox_aggregate ON courier_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_courier_outbox_correlation ON courier_service.outbox_events (correlation_id);
CREATE INDEX ix_courier_inbox_processing ON courier_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_courier_inbox_correlation ON courier_service.inbox_events (correlation_id);
CREATE INDEX ix_assignment_idempotency_expiry ON assignment_service.idempotency_records (expires_at, id);
CREATE INDEX ix_assignment_idempotency_correlation ON assignment_service.idempotency_records (correlation_id);
CREATE INDEX ix_assignment_outbox_poll ON assignment_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_assignment_outbox_aggregate ON assignment_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_assignment_outbox_correlation ON assignment_service.outbox_events (correlation_id);
CREATE INDEX ix_assignment_inbox_processing ON assignment_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_assignment_inbox_correlation ON assignment_service.inbox_events (correlation_id);
CREATE INDEX ix_notification_idempotency_expiry ON notification_adapter_service.idempotency_records (expires_at, id);
CREATE INDEX ix_notification_idempotency_correlation ON notification_adapter_service.idempotency_records (correlation_id);
CREATE INDEX ix_notification_outbox_poll ON notification_adapter_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_notification_outbox_aggregate ON notification_adapter_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_notification_outbox_correlation ON notification_adapter_service.outbox_events (correlation_id);
CREATE INDEX ix_notification_inbox_processing ON notification_adapter_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_notification_inbox_correlation ON notification_adapter_service.inbox_events (correlation_id);
CREATE INDEX ix_map_idempotency_expiry ON map_adapter_service.idempotency_records (expires_at, id);
CREATE INDEX ix_map_idempotency_correlation ON map_adapter_service.idempotency_records (correlation_id);
CREATE INDEX ix_map_outbox_poll ON map_adapter_service.outbox_events (created_at, event_id) WHERE status IN ('PENDING', 'FAILED');
CREATE INDEX ix_map_outbox_aggregate ON map_adapter_service.outbox_events (aggregate_type, aggregate_id, occurred_at);
CREATE INDEX ix_map_outbox_correlation ON map_adapter_service.outbox_events (correlation_id);
CREATE INDEX ix_map_inbox_processing ON map_adapter_service.inbox_events (received_at, id) WHERE processing_status IN ('RECEIVED', 'FAILED');
CREATE INDEX ix_map_inbox_correlation ON map_adapter_service.inbox_events (correlation_id);


COMMIT;
