/**
 * Integration spec for manual capture, run against a Mollie test key (MOLLIE_KEY).
 * Skipped when no key is configured.
 *
 * A full capture needs a customer to authorize the card in Mollie's hosted checkout,
 * so it cannot be automated; see "Manual capture" in the README for the manual checklist.
 */
component extends="testbox.system.BaseSpec" {

	function beforeAll(){
		if ( hasMollieKey() ) {
			variables.mollie = new root.mollie( key = request.mollieKey );
		}
	}

	function run(){
		describe(
			title = "Manual capture",
			skip  = !hasMollieKey(),
			body  = function(){
				beforeEach( function(){
					var created = variables.mollie.createPayment(
						currency    = "EUR",
						value       = "10.00",
						description = "mollie-cfml CapturesSpec",
						redirectUrl = "https://example.com/return",
						method      = [ "creditcard" ],
						captureMode = "manual"
					);
					expect( created.success ).toBeTrue( "createPayment failed: #serializeJSON( created.error )#" );
					variables.payment = created.data;
				} );

				it( "creates an open payment in manual capture mode", function(){
					expect( variables.payment ).toHaveKey( "id" );
					expect( variables.payment.status ).toBe( "open" );
					expect( variables.payment.captureMode ).toBe( "manual" );
				} );

				it( "lists no captures before the payment is authorized", function(){
					var result = variables.mollie.listCaptures( paymentId = variables.payment.id );
					expect( result.success ).toBeTrue();
					expect( result.data.count ).toBe( 0 );
				} );

				it( "rejects a capture on a payment that is not authorized", function(){
					var result = variables.mollie.createCapture( paymentId = variables.payment.id );
					expect( result.success ).toBeTrue();
					expect( result.data.status ).toBe( 422 );
				} );

				it( "rejects a release on a payment that is not authorized", function(){
					var result = variables.mollie.releaseAuthorization( paymentId = variables.payment.id );
					expect( result.success ).toBeTrue();
					expect( result.data.status ).toBe( 422 );
				} );
			}
		);
	}

	private boolean function hasMollieKey(){
		return structKeyExists( request, "mollieKey" ) && len( request.mollieKey ) && request.mollieKey != "xxx";
	}

}
