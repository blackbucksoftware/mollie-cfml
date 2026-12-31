component {

	this.name              = "molliecfml-tests-" & hash( getCurrentTemplatePath() );
	this.sessionManagement = false;

	variables.testsPath = getDirectoryFromPath( getCurrentTemplatePath() );
	variables.rootPath  = reReplaceNoCase( variables.testsPath, "tests[\\/]$", "" );

	this.mappings[ "/root" ]    = variables.rootPath;
	this.mappings[ "/tests" ]   = variables.testsPath;
	this.mappings[ "/testbox" ] = variables.rootPath & "testbox";

	public boolean function onRequestStart( required string targetPage ){
		request.mollieKey = resolveMollieKey();
		return true;
	}

	/**
	 * MOLLIE_KEY from the environment, else from the .env file in the project root, else "".
	 */
	private string function resolveMollieKey(){
		var envKey = createObject( "java", "java.lang.System" ).getenv( "MOLLIE_KEY" );
		if ( !isNull( envKey ) && len( trim( envKey ) ) ) {
			return trim( envKey );
		}

		var envFile = variables.rootPath & ".env";
		if ( fileExists( envFile ) ) {
			for ( var line in listToArray( fileRead( envFile ), chr( 10 ) ) ) {
				line = trim( line );
				if ( reFind( "^MOLLIE_KEY\s*=", line ) ) {
					return trim( listRest( line, "=" ) );
				}
			}
		}
		return "";
	}

}
