BEGIN;

CREATE INDEX ix_order_customers_active_updated ON order_service.customers (updated_at DESC, id) WHERE deleted_at IS NULL;
CREATE INDEX ix_order_customers_correlation ON order_service.customers (correlation_id);
CREATE INDEX ix_order_addresses_customer_active ON order_service.addresses (customer_id, updated_at DESC, id) WHERE deleted_at IS NULL;
CREATE INDEX ix_order_addresses_validation_active ON order_service.addresses (validation_status, updated_at DESC, id) WHERE deleted_at IS NULL;
CREATE INDEX ix_order_addresses_correlation ON order_service.addresses (correlation_id);
CREATE INDEX ix_order_orders_customer_created ON order_service.orders (customer_id, created_at DESC, id);
CREATE INDEX ix_order_orders_status_updated ON order_service.orders (status, updated_at, id);
CREATE INDEX ix_order_orders_cancellation_pending ON order_service.orders (cancellation_requested_at, id) WHERE cancellation_requested_at IS NOT NULL AND cancelled_at IS NULL;
CREATE INDEX ix_order_orders_correlation ON order_service.orders (correlation_id);
CREATE INDEX ix_order_items_order ON order_service.order_items (order_id, id);
CREATE INDEX ix_order_history_aggregate_time ON order_service.order_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_order_history_correlation ON order_service.order_history (correlation_id, transitioned_at DESC);

CREATE UNIQUE INDEX ux_payment_provider_reference ON payment_service.payments (provider_reference) WHERE provider_reference IS NOT NULL;
CREATE INDEX ix_payment_status_updated ON payment_service.payments (status, updated_at, id);
CREATE INDEX ix_payment_pending_reconciliation ON payment_service.payments (updated_at, id) WHERE status = 'PENDING';
CREATE INDEX ix_payment_correlation ON payment_service.payments (correlation_id);
CREATE INDEX ix_payment_history_aggregate_time ON payment_service.payment_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_payment_history_correlation ON payment_service.payment_history (correlation_id, transitioned_at DESC);

CREATE INDEX ix_warehouse_queue ON warehouse_service.preparations (status, created_at, id) WHERE status IN ('NOT_STARTED', 'PREPARING', 'FAILED');
CREATE INDEX ix_warehouse_employee_active ON warehouse_service.preparations (assigned_warehouse_employee_id, updated_at, id) WHERE status = 'PREPARING';
CREATE INDEX ix_warehouse_correlation ON warehouse_service.preparations (correlation_id);
CREATE INDEX ix_warehouse_history_aggregate_time ON warehouse_service.preparation_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_warehouse_history_correlation ON warehouse_service.preparation_history (correlation_id, transitioned_at DESC);

CREATE INDEX ix_delivery_status_updated ON delivery_service.deliveries (status, updated_at, id);
CREATE INDEX ix_delivery_active ON delivery_service.deliveries (updated_at, id) WHERE status NOT IN ('COMPLETED', 'CANCELLED');
CREATE INDEX ix_delivery_assignment ON delivery_service.deliveries (current_assignment_id) WHERE current_assignment_id IS NOT NULL;
CREATE INDEX ix_delivery_awaiting_confirmation ON delivery_service.deliveries (delivered_at, id) WHERE status = 'DELIVERED';
CREATE INDEX ix_delivery_correlation ON delivery_service.deliveries (correlation_id);
CREATE INDEX ix_delivery_history_aggregate_time ON delivery_service.delivery_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_delivery_history_correlation ON delivery_service.delivery_history (correlation_id, transitioned_at DESC);

CREATE INDEX ix_courier_active_updated ON courier_service.couriers (updated_at DESC, id) WHERE deleted_at IS NULL;
CREATE INDEX ix_courier_available ON courier_service.couriers (updated_at, id) WHERE status = 'AVAILABLE' AND deleted_at IS NULL;
CREATE INDEX ix_courier_commitment ON courier_service.couriers (current_commitment_reference) WHERE current_commitment_reference IS NOT NULL;
CREATE INDEX ix_courier_capabilities ON courier_service.couriers USING gin (capability_codes) WHERE deleted_at IS NULL;
CREATE INDEX ix_courier_service_areas ON courier_service.couriers USING gin (service_area_codes) WHERE deleted_at IS NULL;
CREATE INDEX ix_courier_correlation ON courier_service.couriers (correlation_id);
CREATE UNIQUE INDEX ux_courier_reservation_active_courier ON courier_service.courier_reservations (courier_id) WHERE released_at IS NULL AND rejected_at IS NULL;
CREATE UNIQUE INDEX ux_courier_reservation_active_delivery ON courier_service.courier_reservations (delivery_id) WHERE released_at IS NULL AND rejected_at IS NULL;
CREATE INDEX ix_courier_reservation_delivery ON courier_service.courier_reservations (delivery_id, created_at DESC);
CREATE INDEX ix_courier_reservation_correlation ON courier_service.courier_reservations (correlation_id);
CREATE INDEX ix_courier_history_aggregate_time ON courier_service.courier_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_courier_history_correlation ON courier_service.courier_history (correlation_id, transitioned_at DESC);

CREATE UNIQUE INDEX ux_assignment_active_delivery ON assignment_service.assignments (delivery_id) WHERE status IN ('OFFERED', 'ACCEPTED');
CREATE UNIQUE INDEX ux_assignment_active_courier ON assignment_service.assignments (courier_id) WHERE status IN ('OFFERED', 'ACCEPTED');
CREATE INDEX ix_assignment_delivery_history ON assignment_service.assignments (delivery_id, attempt_number DESC);
CREATE INDEX ix_assignment_courier_history ON assignment_service.assignments (courier_id, offered_at DESC);
CREATE INDEX ix_assignment_offer_expiry ON assignment_service.assignments (expires_at, id) WHERE status = 'OFFERED';
CREATE INDEX ix_assignment_status_updated ON assignment_service.assignments (status, updated_at, id);
CREATE INDEX ix_assignment_correlation ON assignment_service.assignments (correlation_id);
CREATE INDEX ix_assignment_history_aggregate_time ON assignment_service.assignment_history (aggregate_id, transitioned_at DESC, id);
CREATE INDEX ix_assignment_history_correlation ON assignment_service.assignment_history (correlation_id, transitioned_at DESC);

CREATE INDEX ix_notification_source_event ON notification_adapter_service.notification_attempts (source_event_id, attempt_number DESC);
CREATE INDEX ix_notification_retryable_failure ON notification_adapter_service.notification_attempts (failed_at, id) WHERE failed_at IS NOT NULL AND retryable IS TRUE AND dead_lettered_at IS NULL;
CREATE INDEX ix_notification_provider_reference ON notification_adapter_service.notification_attempts (provider_reference) WHERE provider_reference IS NOT NULL;
CREATE INDEX ix_notification_correlation ON notification_adapter_service.notification_attempts (correlation_id, created_at DESC);

CREATE INDEX ix_map_cache_expiry ON map_adapter_service.map_lookups (lookup_type, expires_at, id) WHERE completed_at IS NOT NULL AND failure_code IS NULL;
CREATE INDEX ix_map_retryable_failure ON map_adapter_service.map_lookups (created_at, id) WHERE failure_code IS NOT NULL AND retryable IS TRUE;
CREATE INDEX ix_map_correlation ON map_adapter_service.map_lookups (correlation_id, created_at DESC);

COMMIT;
