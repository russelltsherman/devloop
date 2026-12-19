#!/usr/bin/env bash
set -euo pipefail
git init -q -b main
mkdir -p src
cat > GLOSSARY.md <<'MD'
# Shop

An online store: customers place orders, which are fulfilled and billed.

## Language

**Order**:
A **Customer**'s request to buy one or more products, made of order lines.
_Avoid_: Purchase, basket

**Cancellation**:
The withdrawal of a whole **Order** by its **Customer** before it ships.
_Avoid_: Void, abort

**Customer**:
A person or organization that places an **Order**.
_Avoid_: Client, buyer, account
MD
cat > src/cancel.go <<'GO'
package orders

// Cancel withdraws the whole order. Individual lines cannot be cancelled.
func (s *Service) Cancel(ctx context.Context, orderID string) error {
	o, err := s.repo.Get(ctx, orderID)
	if err != nil {
		return err
	}
	if o.Shipped {
		return ErrAlreadyShipped
	}
	o.Status = StatusCancelled
	return s.repo.Save(ctx, o)
}
GO
git add -A && git -c user.name=eval -c user.email=eval@example.invalid commit -q -m initial
