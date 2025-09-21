public without sharing class UsSmartyAddressValidationProvider implements AddressValidationProvider {

    private static final String BASE_US_URL =
            SmartyCustomAuthenticator.generateEndpointUrl('callout:US_Street_Smarty_API');
    private static final String STATUS_PRECISION_NONE = 'none';

    public Boolean validate(String country, String postalCode, String state, String city, String street) {
        String requestUrl = buildRequestUrl(postalCode, state, city, street);
        System.debug('requestUrl: ' + requestUrl);

        HttpResponse response = Utility.sendGetRequest(requestUrl);

        return extractValidityFromResponse(response);
    }

    private static String buildRequestUrl(String postalCode, String state, String city, String street) {
        String url = BASE_US_URL;

        url = Utility.appendParam(url, 'zipcode', postalCode);
        url = Utility.appendParam(url, 'state', state);
        url = Utility.appendParam(url, 'city', city);
        url = Utility.appendParam(url, 'street', street);

        return url;
    }

    private static Boolean extractValidityFromResponse(HttpResponse response) {
        Boolean isValidAddress = false;

        if (response.getStatusCode() == 200) {
            List<Object> objects = (List<Object>) JSON.deserializeUntyped(response.getBody());

            if (objects != null && objects.size() == 1) {
                Map<String, Object> mapResp = (Map<String, Object>) objects.get(0);

                if (mapResp.containsKey('metadata')) {
                    Map<String, Object> metadata = (Map<String, Object>) mapResp.get('metadata');
                    Object precisionVal = metadata.get('precision');

                    System.debug('precision: ' + precisionVal);

                    if (precisionVal != null && String.valueOf(precisionVal) != STATUS_PRECISION_NONE) {
                        isValidAddress = true;
                    }
                }
            }
        }

        return isValidAddress;
    }
}