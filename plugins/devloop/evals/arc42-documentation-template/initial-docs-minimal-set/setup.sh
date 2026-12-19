#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
cat > README.md <<'MD'
# Order Platform

Customers browse products and place orders through the storefront. The storefront calls the Order API, which stores orders in PostgreSQL and publishes an event to the `order-events` RabbitMQ queue for every order placed. The Fulfilment Worker consumes `order-events` and marks orders as shipped.

Payments are taken through Stripe. Order confirmation and shipping emails are sent through SendGrid.

## What matters

- Checkout must stay up: the business loses money for every minute it is down.
- An order must never be lost once the customer has paid.
MD
cat > docker-compose.yml <<'YML'
services:
  storefront:
    build: ./storefront   # Next.js
    ports: ["3000:3000"]
    environment:
      ORDER_API_URL: http://order-api:8080
  order-api:
    build: ./order-api    # Go
    environment:
      DATABASE_URL: postgres://orders@postgres:5432/orders
      AMQP_URL: amqp://rabbitmq:5672
      PUBLISH_QUEUE: order-events
      STRIPE_API_URL: https://api.stripe.com
  fulfilment-worker:
    build: ./fulfilment-worker   # Go
    environment:
      DATABASE_URL: postgres://orders@postgres:5432/orders
      AMQP_URL: amqp://rabbitmq:5672
      CONSUME_QUEUE: order-events
      SENDGRID_API_URL: https://api.sendgrid.com
  postgres:
    image: postgres:16
  rabbitmq:
    image: rabbitmq:3
YML
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
