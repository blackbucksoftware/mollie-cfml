# mollie-cfml

**mollie-cfml** is a CFML library for interacting with the Mollie API v2. [Mollie](https://mollie.com) is a Payment Service Provider (PSP) focusing on the European market.

## Installation
This wrapper can be installed as standalone library or as a ColdBox Module. Either approach requires a simple CommandBox command:

```
$ box install molliecfml
```

Alternatively the git repository can be cloned.

### Standalone Usage

Once the library has been installed, the core `mollie` component can be instantiated directly:

```cfc
mollie = new path.to.molliecfml.mollie(
    key = 'YOUR_MOLLIE_API_KEY',
    baseUrl = 'https://api.mollie.com/v2'
);
```

### ColdBox Module

To use the library as a ColdBox Module, add the init arguments to the `moduleSettings` struct in `config/Coldbox.cfc`:

```cfc
moduleSettings = {
    molliecfml: {
        key: 'YOUR_MOLLIE_API_KEY',
        baseUrl: 'https://api.mollie.com/v2'
    }
}
```

You can subsequently reference the library via the injection DSL: `mollie@molliecfml`:

```cfc
property name="mollie" inject="mollie@molliecfml";
```

## Getting Started

```
<!--- Create a payment and send the user to Mollie's checkout --->
<cfset paymentLink = mollie.createPayment(
        currency = "EUR",
        value = "20.00",
        description = "My Item",
        redirectUrl = "https://my.site.com/thankyou",
        webhookUrl = "https://my.site.com/mollie",
        method = "[sofort,giropay,creditcard,applepay,ideal,eps]",
        metadata = [ { "orderid": "ABC001" } ]
    ) />

<cflocation url=paymentLink.data._links.checkout.href addtoken=false />    
```

## Configuration

The only required config parameter is your Mollie API `key`. **mollie-cfml** will happily accept both test and live keys.
The `baseUrl` parameter is optional and defaults to `https://api.mollie.com/v2`. 


## Responses

Mollie's API returns JSON objects in response to all requests. **mollie-cfml** deserializes this response into a CFML struct and makes it available under the `data` key.

Responses to API calls are all returned as structs in the following format:

```cfc
{
    data: {}                // struct containing the body of the response
    error: {}               // struct containing error messages received
    success: true|false    // boolean containing the overall result of the request
}
```
## Methods Available

**mollie-cfml** currently covers these methods of the Mollie API v2:


| Mollie API    | methods available           |   |
|---------------|-----------------------------|---|
| [Payments](https://docs.mollie.com/reference/v2/payments-api/overview)      | createPayment()             |   |
|               | getPayment()                |   |
|               | updatePayment()             |   |
|               | cancelPayment()             |   |
|               | listPayments()              |   |
|               | releaseAuthorization()      |   |
| [Captures](https://docs.mollie.com/reference/captures-api)      | createCapture()             |   |
|               | getCapture()                |   |
|               | listCaptures()              |   |
| [Methods](https://docs.mollie.com/reference/v2/methods-api/overview)       | listMethods()               |   |
|               | listAllMethods()            |   |
|               | getMethod()                 |   |
| [Refunds](https://docs.mollie.com/reference/v2/refunds-api/overview)       | createRefund()              |   |
|               | getRefund()                 |   |
|               | cancelRefund()              |   |
|               | listRefunds()               |   |
|               | listAllRefunds()            |   |
| [Chargebacks](https://docs.mollie.com/reference/v2/chargebacks-api/overview)   | getChargeback()             |   |
|               | listChargebacks()           |   |
|               | listAllChargebacks()        |   |
| [Customers](https://docs.mollie.com/reference/v2/customers-api/overview)     | createCustomer()            |   |
|               | getCustomer()               |   |
|               | updateCustomer()            |   |
|               | deleteCustomer()            |   |
|               | listCustomers()             |   |
|               | createCustomerPayment()     |   |
|               | listCustomerPayments()      |   |
| [Mandates](https://docs.mollie.com/reference/v2/mandates-api/overview)      | createMandate()             |   |
|               | getMandate()                |   |
|               | revokeMandate()             |   |
|               | listMandates()              |   |
| [Subscriptions](https://docs.mollie.com/reference/v2/subscriptions-api/overview) | createSubscription()        |   |
|               | getSubscription()           |   |
|               | updateSubscription()        |   |
|               | cancelSubscription()        |   |
|               | listCustomerSubscriptions() |   |
|               | listAllSubscriptions()      |   |
|               | listSubscriptionPayments()  |   |
| [Settlements](https://docs.mollie.com/reference/v2/settlements-api/overview)   | getSettlement()             |   |
|               | listSettlementPayments()    |   |
|               | listSettlementRefunds()     |   |
|               | listSettlementChargebacks() |   |
| [Invoices](https://docs.mollie.com/reference/v2/invoices-api/overview)      | getInvoice()                |   |
|               | listInvoices()               |   |


## Manual capture

By default Mollie collects a payment as soon as the customer authorizes it (*automatic capture*). With *manual capture*, the authorization only places a hold on the customer's funds, and you collect them later with one or more captures. This is mainly used for credit cards, but Mollie also supports it for e.g. Klarna, Billie and PayPal. See Mollie's [Place a hold for a payment](https://docs.mollie.com/docs/place-a-hold-for-a-payment) guide.

```
<!--- 1. Create the payment with captureMode "manual" and send the customer to checkout --->
<cfset payment = mollie.createPayment(
        currency = "EUR",
        value = "20.00",
        description = "My Item",
        redirectUrl = "https://my.site.com/thankyou",
        webhookUrl = "https://my.site.com/mollie",
        method = [ "creditcard" ],
        captureMode = "manual"
    ) />

<!--- 2. Once the payment's status is "authorized", capture it before payment.data.captureBefore --->
<cfset capture = mollie.createCapture( paymentId = payment.data.id ) />

<!--- ... or capture part of it (multiple captures on cards must be enabled by Mollie) --->
<cfset capture = mollie.createCapture( paymentId = payment.data.id, currency = "EUR", value = "5.00" ) />

<!--- ... or release the hold without capturing. Mollie answers 202 with an empty body, so data stays "" --->
<cfset release = mollie.releaseAuthorization( paymentId = payment.data.id ) />
```

To let Mollie capture a card payment automatically after a delay (at most 7 days), pass `captureDelay` (e.g. `"2 days"`) instead of `captureMode = "manual"`. `createCustomerPayment()` accepts `captureMode` and `captureDelay` as well.

Note that, like every other method, the capture methods return `success: true` when Mollie answers with an error such as `422` (e.g. capturing after the authorization expired). Check `data.status` for those.

### Manual test checklist

Capturing can't be fully automated, because a customer has to authorize the card in Mollie's hosted checkout. With a test key:

1. `createPayment( ..., method = [ "creditcard" ], captureMode = "manual" )` and open `data._links.checkout.href`.
2. Pay with a Mollie test card. `getPayment()` now shows `status: "authorized"` and a `captureBefore` date.
3. `createCapture()` for part of the amount. `listCaptures()` returns it; `getCapture()` shows `status` `pending`, then `succeeded`.
4. Create a second manual-capture payment, authorize it, then call `releaseAuthorization()`. `getPayment()` eventually shows `status: "canceled"`.

## Tests

Start a server with `box server start` and open `http://127.0.0.1:45000/tests/runner.cfm`. Specs that call Mollie need a test key in `MOLLIE_KEY` (environment variable or a `.env` file, see `.env.example`) and are skipped without one.

## Todo
* Add ColdBox interceptors
* Write more tests
* Report Mollie error responses (4xx) as `success: false`

## Acknowledgements

This project was inspired by stripecfml created by [jcberquist](https://github.com/jcberquist).