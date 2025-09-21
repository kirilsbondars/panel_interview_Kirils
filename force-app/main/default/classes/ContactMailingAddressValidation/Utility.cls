/**
 * Created by kibon on 21.09.2025.
 */

public without sharing class Utility {

    public static String appendParam(String url, String key, String value) {
        if (String.isBlank(value)) return url;
        String sep = url.contains('?') ? '&' : '?';
        return url + sep + key + '=' + EncodingUtil.urlEncode(value, 'UTF-8');
    }

    public static HttpResponse sendGetRequest(String requestUrl) {
        HttpRequest request = new HttpRequest();
        request.setEndpoint(requestUrl);
        request.setMethod('GET');
        return new Http().send(request);
    }
}