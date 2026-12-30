# mollie-cfml

A CFML client for the Mollie Payments API v2. Terms follow Mollie's own vocabulary, so the docs and this library use the same words.

## Capture

**Capture mode**:
Whether a payment's funds are collected as soon as the customer authorizes it (*automatic*) or only when the merchant asks for it later (*manual*).
_Avoid_: Charge type, payment flow

**Automatic capture**:
The default capture mode, in which an authorized payment is collected straight away, or after a capture delay.
_Avoid_: Immediate charge, direct payment, "charging right away"

**Manual capture**:
The capture mode in which the customer's authorization only places a hold, and the merchant collects funds later with one or more captures.
_Avoid_: Authorize-then-capture, pre-auth, delayed charge

**Authorization**:
A hold on the customer's funds that the payment method grants once the customer approves a manual-capture payment. It lasts until it is captured, released or expired.
_Avoid_: Hold, reservation, pre-authorization

**Capture**:
The collection of all or part of an authorized amount. One payment can have several captures.
_Avoid_: Charge, settlement, collection

**Partial capture**:
A capture for less than the remaining authorized amount.
_Avoid_: Split capture

**Capture delay**:
A period of up to 7 days after which Mollie performs an automatic capture of an authorized card payment by itself.
_Avoid_: Scheduled capture, deferred capture

**Release**:
Giving up the remaining authorization on a payment without capturing it, so that the customer's funds are freed.
_Avoid_: Void, cancel authorization, cancel payment

**Capture deadline**:
The moment (Mollie's `captureBefore`) after which a capture on an authorization is no longer guaranteed to succeed.
_Avoid_: Expiry date, authorization expiry
