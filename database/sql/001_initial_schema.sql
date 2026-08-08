BEGIN;

CREATE SCHEMA IF NOT EXISTS order_service;
CREATE SCHEMA IF NOT EXISTS payment_service;
CREATE SCHEMA IF NOT EXISTS warehouse_service;
CREATE SCHEMA IF NOT EXISTS delivery_service;
CREATE SCHEMA IF NOT EXISTS courier_service;
CREATE SCHEMA IF NOT EXISTS assignment_service;
CREATE SCHEMA IF NOT EXISTS notification_adapter_service;
CREATE SCHEMA IF NOT EXISTS map_adapter_service;

COMMENT ON SCHEMA order_service IS 'Exclusively owned by Order Service.';
COMMENT ON SCHEMA payment_service IS 'Exclusively owned by Payment Service.';
COMMENT ON SCHEMA warehouse_service IS 'Exclusively owned by Warehouse Service.';
COMMENT ON SCHEMA delivery_service IS 'Exclusively owned by Delivery Service.';
COMMENT ON SCHEMA courier_service IS 'Exclusively owned by Courier Service.';
COMMENT ON SCHEMA assignment_service IS 'Exclusively owned by Assignment Service.';
COMMENT ON SCHEMA notification_adapter_service IS 'Exclusively owned by Notification Adapter Service.';
COMMENT ON SCHEMA map_adapter_service IS 'Exclusively owned by Map Adapter Service.';

CREATE TABLE order_service.customers (
    id uuid PRIMARY KEY,
    display_name varchar(200) NOT NULL,
    verified_contact_channels jsonb NOT NULL,
    consent_reference varchar(200),
    privacy_metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE order_service.addresses (
    id uuid PRIMARY KEY,
    customer_id uuid NOT NULL,
    country_code char(2) NOT NULL,
    region varchar(120),
    city varchar(120) NOT NULL,
    street_line_1 varchar(200) NOT NULL,
    street_line_2 varchar(200),
    postal_code varchar(20) NOT NULL,
    delivery_instructions varchar(500),
    validation_status varchar(32) NOT NULL,
    latitude numeric(9,6),
    longitude numeric(9,6),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE order_service.orders (
    id uuid PRIMARY KEY,
    customer_id uuid NOT NULL,
    address_snapshot jsonb NOT NULL,
    status varchar(32) NOT NULL,
    fulfillment_amount numeric(14,2) NOT NULL,
    currency char(3) NOT NULL,
    cancellation_requested_at timestamptz,
    cancelled_at timestamptz,
    completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE order_service.order_items (
    id uuid PRIMARY KEY,
    order_id uuid NOT NULL,
    external_product_reference varchar(128) NOT NULL,
    display_description varchar(300) NOT NULL,
    quantity integer NOT NULL,
    handling_metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    created_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE order_service.order_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE payment_service.payments (
    id uuid PRIMARY KEY,
    order_id uuid NOT NULL,
    fulfillment_amount numeric(14,2) NOT NULL,
    currency char(3) NOT NULL,
    status varchar(32) NOT NULL,
    provider_reference varchar(200),
    provider_idempotency_key varchar(200) NOT NULL,
    failure_reason_category varchar(64),
    authorized_at timestamptz,
    void_requested_at timestamptz,
    voided_at timestamptz,
    reconciliation_started_at timestamptz,
    reconciliation_completed_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE payment_service.payment_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE warehouse_service.preparations (
    id uuid PRIMARY KEY,
    order_id uuid NOT NULL,
    status varchar(32) NOT NULL,
    assigned_warehouse_employee_id uuid,
    attempt_reference varchar(128),
    order_items_checked boolean NOT NULL DEFAULT false,
    packaging_checked boolean NOT NULL DEFAULT false,
    evidence_reference varchar(200),
    failure_reason_category varchar(64),
    started_at timestamptz,
    ready_at timestamptz,
    failed_at timestamptz,
    cancelled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE warehouse_service.preparation_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE delivery_service.deliveries (
    id uuid PRIMARY KEY,
    order_id uuid NOT NULL,
    address_snapshot jsonb NOT NULL,
    status varchar(32) NOT NULL,
    current_assignment_id uuid,
    pickup_evidence_reference varchar(200),
    handoff_evidence_reference varchar(200),
    confirmation_evidence_reference varchar(200),
    confirmation_actor_type varchar(64),
    confirmation_actor_id uuid,
    failure_reason_category varchar(64),
    picked_up_at timestamptz,
    delivered_at timestamptz,
    confirmed_at timestamptz,
    completed_at timestamptz,
    cancelled_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE delivery_service.delivery_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE courier_service.couriers (
    id uuid PRIMARY KEY,
    identity_reference varchar(200) NOT NULL,
    verified_contact jsonb NOT NULL,
    capability_codes text[] NOT NULL DEFAULT ARRAY[]::text[],
    service_area_codes text[] NOT NULL DEFAULT ARRAY[]::text[],
    status varchar(32) NOT NULL,
    current_commitment_reference uuid,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    deleted_at timestamptz,
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE courier_service.courier_reservations (
    id uuid PRIMARY KEY,
    reservation_request_id uuid NOT NULL,
    courier_id uuid NOT NULL,
    delivery_id uuid NOT NULL,
    reserved_at timestamptz,
    released_at timestamptz,
    rejected_at timestamptz,
    failure_reason_category varchar(64),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    correlation_id uuid NOT NULL,
    request_id uuid
);

CREATE TABLE courier_service.courier_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE assignment_service.assignments (
    id uuid PRIMARY KEY,
    delivery_id uuid NOT NULL,
    courier_id uuid NOT NULL,
    reservation_request_id uuid NOT NULL,
    status varchar(32) NOT NULL,
    attempt_number integer NOT NULL,
    offered_at timestamptz NOT NULL,
    expires_at timestamptz NOT NULL,
    responded_at timestamptz,
    completed_at timestamptz,
    cancelled_at timestamptz,
    failure_reason_category varchar(64),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    created_by uuid,
    updated_by uuid,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

CREATE TABLE assignment_service.assignment_history (
    id uuid PRIMARY KEY,
    aggregate_id uuid NOT NULL,
    event_action_type varchar(128) NOT NULL,
    previous_status varchar(32),
    new_status varchar(32) NOT NULL,
    transitioned_at timestamptz NOT NULL,
    actor_type varchar(64) NOT NULL,
    actor_id uuid,
    reason_category varchar(64),
    reason varchar(500),
    correlation_id uuid NOT NULL,
    request_id uuid,
    causation_id uuid,
    source_service varchar(100) NOT NULL,
    metadata jsonb,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);

CREATE TABLE notification_adapter_service.notification_attempts (
    id uuid PRIMARY KEY,
    source_event_id uuid NOT NULL,
    channel varchar(16) NOT NULL,
    attempt_number integer NOT NULL,
    provider_reference varchar(200),
    accepted_by_provider_at timestamptz,
    delivered_by_provider_at timestamptz,
    failed_at timestamptz,
    dead_lettered_at timestamptz,
    retryable boolean,
    failure_code varchar(64),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    correlation_id uuid NOT NULL,
    request_id uuid
);

CREATE TABLE map_adapter_service.map_lookups (
    id uuid PRIMARY KEY,
    lookup_type varchar(32) NOT NULL,
    request_hash char(64) NOT NULL,
    provider_reference varchar(200),
    source varchar(100),
    observed_at timestamptz,
    latitude numeric(9,6),
    longitude numeric(9,6),
    distance_meters bigint,
    duration_seconds bigint,
    result_payload jsonb,
    failure_code varchar(64),
    retryable boolean,
    completed_at timestamptz,
    expires_at timestamptz,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    version bigint NOT NULL DEFAULT 1,
    correlation_id uuid NOT NULL,
    request_id uuid NOT NULL
);

COMMENT ON TABLE order_service.customers IS 'Customer entity owned exclusively by Order Service.';
COMMENT ON TABLE order_service.addresses IS 'Reusable Address entity owned exclusively by Order Service.';
COMMENT ON TABLE order_service.orders IS 'Order aggregate owned exclusively by Order Service.';
COMMENT ON TABLE order_service.order_items IS 'Immutable OrderItem records owned by Order Service.';
COMMENT ON TABLE payment_service.payments IS 'Payment aggregate owned exclusively by Payment Service.';
COMMENT ON TABLE warehouse_service.preparations IS 'Warehouse preparation operational state owned by Warehouse Service.';
COMMENT ON TABLE delivery_service.deliveries IS 'Delivery aggregate owned exclusively by Delivery Service.';
COMMENT ON TABLE courier_service.couriers IS 'Courier aggregate owned exclusively by Courier Service.';
COMMENT ON TABLE courier_service.courier_reservations IS 'Courier reservation records owned by Courier Service; Delivery identifiers are cross-service references without foreign keys.';
COMMENT ON TABLE assignment_service.assignments IS 'Assignment aggregate owned exclusively by Assignment Service.';
COMMENT ON TABLE notification_adapter_service.notification_attempts IS 'Notification delivery attempts owned by Notification Adapter Service; operational state is derived from timestamps.';
COMMENT ON TABLE map_adapter_service.map_lookups IS 'Cached provider-derived map lookup records owned by Map Adapter Service.';

COMMIT;
