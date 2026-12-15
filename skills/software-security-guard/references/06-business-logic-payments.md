# 06 Business Logic & Payments

## Pricing & cart
- Server loads price, tax, shipping, discount from DB/config by product ID; ignores any client-sent price/total/currency.
- Quantity: positive integer, max per item/order, DB `CHECK (quantity > 0)`; reject decimals, negatives, huge numbers, overflow.
- Currency and rounding: integer minor units (paise/cents); no float money math.
- Recalculate totals at payment creation AND at fulfilment.
- Tamper tests: change price, quantity -1, 0, 1e9, swap product ID, change currency, add free item, reuse an old cart.

## Payment verification (Stripe, Razorpay, PayPal, Cashfree, PhonePe, UPI gateways)
- Never mark paid from the client success redirect or a client callback alone.
- Verify via server: webhook with signature validation on RAW body (Stripe `constructEvent`, Razorpay `validateWebhookSignature` / HMAC of `order_id|payment_id` with key_secret), or fetch payment status from provider API.
- Check amount, currency, order ID, merchant/account, status = captured/succeeded.
- Idempotency: store processed event IDs; unique constraint on payment ID; handle retries and out-of-order events.
- Replay protection: timestamp tolerance on signed webhooks.
- Webhook endpoint: no auth bypass beyond signature, returns quickly, rate limited, doesn't leak errors.
- Refunds: server-side, authorized roles only, amount ≤ captured, logged.
- Subscription state from provider webhooks (renewal, cancel, failed payment, dispute) mirrored correctly; access revoked on lapse.
- Use hosted checkout/elements so card data never hits our servers (PCI SAQ A).
- Test mode keys never in production; live keys never in dev.

## Coupons, credits, referrals, wallets, rewards
- Validation server-side: exists, active, not expired, min order, product/user eligibility, per-user and global usage limits.
- Atomic redemption: DB transaction with row lock (`SELECT … FOR UPDATE`) or conditional update (`UPDATE … SET used = used + 1 WHERE id=$1 AND used < max`) + unique constraint (user_id, coupon_id).
- Wallet/balance changes as append-only ledger entries; balance never directly settable by client; non-negative constraint.
- Referral abuse: self-referral, multi-account farming (device/email/phone checks), reward only after qualifying paid action.
- Free trial abuse: one per verified identity/payment method.
- Stacking rules for multiple discounts enforced server-side.

## Race conditions (TOCTOU)
- Test parallel requests (e.g. 20 simultaneous) on: coupon redeem, withdraw, transfer, stock decrement, vote/like, invite accept, signup with same email, booking a slot. Only one should succeed where limited.
- Fix with transactions + locks, unique constraints, conditional updates, idempotency keys.

## Workflow / state machine
- Order status transitions enforced server-side (can't jump from `pending` to `shipped`; can't cancel after ship unless allowed).
- Steps can't be skipped (checkout without shipping, KYC skip, email-verify skip, MFA skip).
- Multi-step forms validated at final submit, not only per step.

## Inventory & bookings
- Stock decrement atomic; overselling prevented; reserved stock released on timeout.
- Booking slots unique constraint; time zone handled server-side.

## Limits & quotas
- Plan limits (seats, projects, AI credits, storage) enforced server-side on every create path including API and imports.
- Downgrade enforces limits; deleted resources free quota correctly.

## Abuse & fraud signals
- Velocity checks on signups, orders, card attempts (card testing), OTP sends.
- Bot protection on high-value flows (Cloudflare Turnstile free).
- Admin alerts for unusual refunds, payouts, role changes.
