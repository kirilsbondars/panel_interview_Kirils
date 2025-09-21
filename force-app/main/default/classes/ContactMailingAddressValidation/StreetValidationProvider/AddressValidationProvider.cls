public interface AddressValidationProvider {
    Boolean validate(String country, String postalCode, String state, String city, String street);
}