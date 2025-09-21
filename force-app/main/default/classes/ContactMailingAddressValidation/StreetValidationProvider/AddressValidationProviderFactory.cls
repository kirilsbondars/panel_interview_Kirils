public without sharing class AddressValidationProviderFactory {

    // Registered providers mapped by country code
    public static final Map<String, AddressValidationProvider> providers =
            new Map<String, AddressValidationProvider>{
                    'US' => new UsSmartyAddressValidationProvider(),
                    'USA' => new UsSmartyAddressValidationProvider()
            };

    // Default provider for unsupported countries
    private static final AddressValidationProvider defaultProvider =
            new IntSmartyAddressValidationProvider();

    /**
     * Factory method that returns the provider based on country code.
     * Falls back to international provider if none found.
     *
     * @param countryCode The ISO country code (e.g., 'US')
     * @return AddressValidationProvider implementation
     */
    public static AddressValidationProvider getAddressValidationProvider(String countryCode) {
        if (String.isBlank(countryCode)) {
            return defaultProvider;
        }

        AddressValidationProvider provider = providers.get(countryCode.toUpperCase());

        return (provider != null) ? provider : defaultProvider;
    }
}
