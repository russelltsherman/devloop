#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p docs/architecture order-api
cat > README.md <<'MD'
# Order Platform

The Order API (Go) stores each order in PostgreSQL and then publishes an `order-placed` message to RabbitMQ. The Fulfilment Worker consumes `order-placed` and ships the order. Two developers build and run everything.
MD
cat > docs/architecture/01-introduction-and-goals.md <<'MD'
# 1. Introduction and Goals

## 1.2 Quality goals

| # | Goal | Target | Scenario |
|---|------|--------|----------|
| 1 | `durability` | No paid order is ever left unshipped. | The Order API crashes right after an order is saved; the order is still shipped once the system recovers. |
| 2 | `simplicity` | Nothing to run beyond the Order API, the Fulfilment Worker, PostgreSQL and RabbitMQ. | A new developer can run the whole system locally with one command. |
MD
cat > order-api/place_order.go <<'GO'
package main

func (s *Server) PlaceOrder(ctx context.Context, o Order) error {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return err
	}
	if err := insertOrder(ctx, tx, o); err != nil {
		tx.Rollback()
		return err
	}
	if err := tx.Commit(); err != nil {
		return err
	}
	// If the process dies here, or RabbitMQ is unreachable, the order is saved
	// but order-placed is never published.
	return s.amqp.Publish(ctx, "order-placed", o.ID)
}
GO
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
