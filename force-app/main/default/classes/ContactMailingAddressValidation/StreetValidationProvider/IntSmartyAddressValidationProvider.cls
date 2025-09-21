public without sharing class IntSmartyAddressValidationProvider implements AddressValidationProvider {

    private static final String BASE_INTERNATIONAL_URL =
            SmartyCustomAuthenticator.generateEndpointUrl('callout:International_Street_Smarty_API');
    private static final String STATUS_VERIFIED = 'Verified';

    public Boolean validate(String country, String postalCode, String state, String city, String street) {
        String requestUrl = buildRequestUrl(country, postalCode, city, street);
        System.debug('requestUrl: ' + requestUrl);

        HttpResponse response = Utility.sendGetRequest(requestUrl);

        return extractValidityFromResponse(response);
    }

    private static String buildRequestUrl(String country, String postalCode, String city, String street) {
        String url = BASE_INTERNATIONAL_URL;

        url = Utility.appendParam(url, 'country', country);
        url = Utility.appendParam(url, 'postal_code', postalCode);
        url = Utility.appendParam(url, 'locality', city);
        url = Utility.appendParam(url, 'address1', street);

        return url;
    }

    private static Boolean extractValidityFromResponse(HttpResponse response) {
        Boolean isValidAddress = false;

        if (response != null && response.getStatusCode() == 200) {
            final String body = response.getBody();
            System.debug('body: ' + body);

            List<Object> root = (List<Object>) JSON.deserializeUntyped(body);
            if (root != null && !root.isEmpty()) {
                Object first = root[0];

                if (first instanceof Map<String, Object>) {
                    Map<String, Object> mapResp = (Map<String, Object>) first;

                    Object analysisObj = mapResp.get('analysis');
                    if (analysisObj instanceof Map<String, Object>) {
                        Map<String, Object> analysis = (Map<String, Object>) analysisObj;

                        Object statusObj = analysis.get('verification_status');
                        String status = statusObj == null ? null : String.valueOf(statusObj);

                        System.debug('verificationStatus: ' + status);

                        isValidAddress = STATUS_VERIFIED.equals(status);
                    }
                }
            }
        }

        return isValidAddress;
    }
}