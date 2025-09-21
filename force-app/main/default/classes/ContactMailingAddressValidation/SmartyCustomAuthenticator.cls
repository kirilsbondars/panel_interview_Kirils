/**
 * Created by kibon on 21.09.2025.
 */

public without sharing class SmartyCustomAuthenticator {

    public static String generateEndpointUrl(String callout) {
        SF_Custom_Integration__mdt connectionData = getAuthenticationMetadata();

        String authUrl = callout;
        authUrl += '?auth-id=' + connectionData.Auth_Id__c;
        authUrl += '&auth-token=' + connectionData.Auth_Token__c;

        return authUrl;
    }

    private static SF_Custom_Integration__mdt getAuthenticationMetadata() {
        List<SF_Custom_Integration__mdt> connectionData = [
                SELECT Auth_Id__c, Auth_Token__c
                FROM SF_Custom_Integration__mdt
                LIMIT 1
        ];

        return connectionData[0];
    }
}