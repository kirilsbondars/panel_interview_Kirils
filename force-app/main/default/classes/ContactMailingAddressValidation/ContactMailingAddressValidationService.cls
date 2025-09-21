public without sharing class ContactMailingAddressValidationService {
    public final static Integer MAX_CALLOUTS = Limits.getLimitCallouts();

    public static void validateContactAddressesAsync(List<Id> ids) {
        ContactMailingAddressValidationBatch job = new ContactMailingAddressValidationBatch(ids);
        Database.executeBatch(job, MAX_CALLOUTS);
    }

    public static Contact validateContactAddress(Id contactId) {
        List<Contact> contacts = getContacts(new List<Id>{contactId});

        if (contacts.isEmpty()) {
            throw new ContactException('Wrong or empty contact');
        }

        contacts = validateContactAddresses(contacts);

        return contacts[0];
    }

    public static List<Contact> validateContactAddresses(List<Contact> contacts) {
        for (Contact contact : contacts) {
            AddressValidationProvider provider =
                    AddressValidationProviderFactory.getAddressValidationProvider(contact.MailingCountry);

            Boolean isValidAddresses = provider.validate(
                    contact.MailingCountry,
                    contact.MailingPostalCode,
                    contact.MailingState,
                    contact.MailingCity,
                    contact.MailingStreet
            );

            if (isValidAddresses != contact.AddressValid__c) {
                contact.AddressValid__c = isValidAddresses;
            }
        }

        update contacts;

        return contacts;
    }

    private static List<Contact> getContacts(List<Id> ids) {
        return [
                SELECT MailingCountry, MailingPostalCode, MailingState, MailingCity, MailingStreet, AddressValid__c
                FROM Contact
                WHERE Id IN :ids
        ];
    }

    public class ContactException extends Exception {}
}